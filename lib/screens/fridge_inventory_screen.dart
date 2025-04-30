import 'package:flutter/material.dart';
//import 'package:intl/intl.dart';
import '../models/fridge_item.dart';
import '../services/fridge_service.dart';
import '../widgets/fridge_item_tile.dart';
import 'add_item_screen.dart';
import 'message_screen.dart';
import 'grocery_screen.dart';
import 'profile_screen.dart';
import 'dart:async';
import '../services/user_service.dart';    
//import '../services/user_service.dart';
import '../models/user_profile.dart';

enum SortBy {category, expiration, priority}

extension on String {
  String capitalize() => isEmpty ? this : (this[0].toUpperCase() + substring(1));
}

class FridgeInventoryScreen extends StatefulWidget {
  const FridgeInventoryScreen({super.key});

  @override
  State<FridgeInventoryScreen> createState() => _FridgeInventoryScreenState();
}

class _FridgeInventoryScreenState extends State<FridgeInventoryScreen> {
  int _currentIndex = 1;
  final _service = FridgeService();
  SortBy _sortBy = SortBy.expiration;
  final _userSvc = UserService();             
  late StreamSubscription _profileSub;        //subscription

  //bottom navigation (0 = Messages, 1 = Fridge, 2 = Grocery)
  static const List<Widget> _otherPages = [
    MessageScreen(),
    SizedBox.shrink(),
    GroceryListScreen(),
  ];

  String? _myUid;
  String? _aptId;
  List<UserProfile> _roommates = [];
  String? _selectedUid;            //which fridge to show

  late StreamSubscription<UserProfile> _mySub;
  late StreamSubscription<List<UserProfile>> _otherSub;

  @override
  void initState() {
    super.initState();

    //subscribe to my profile changes
    _mySub = _userSvc.watchMyProfile().listen((me) {
      setState(() {
        _myUid      = me.uid;
        _aptId      = me.apartmentId;
        //initialize sort from saved preference
        _sortBy     = SortBy.values.firstWhere(
          (e) => e.name == me.defaultSort.toLowerCase(),
          orElse: () => SortBy.expiration,
        );
        //default to my fridge
        _selectedUid ??= me.uid;
      });

      //with apartmentId, subscribe to roommates
      _otherSub.cancel();
      if (me.apartmentId != null && me.apartmentId!.isNotEmpty) {
        _otherSub = _userSvc
            .watchOtherUsers(me.apartmentId!)
            .listen((all) {
          setState(() {
            _roommates = all
                .where((u) => u.privacy == 'Roommates')
                .toList();
          });
        });
      }
    });
    // initialize an empty roommate subscription
    _otherSub = const Stream<List<UserProfile>>.empty()
        .listen((_) {});
  }

  @override
  void dispose() {
    _profileSub.cancel();  //cleanup
    _mySub.cancel();
    _otherSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Messages', 'Fridge Inventory', 'Grocery List'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        actions: [
          StreamBuilder<UserProfile>(
            stream: UserService().watchMyProfile(),
            builder: (ctx, snap) {
              final photoURL = snap.hasData ? snap.data!.photoURL : null;
              return IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
                icon: CircleAvatar(
                  radius: 16,
                  backgroundImage:
                      photoURL != null ? NetworkImage(photoURL) : null,
                  child: photoURL == null
                      ? const Icon(Icons.person, size: 20)
                      : null,
                ),
              );
            },
          ),
        ],
      ),
      body: _currentIndex == 1
          ? _buildFridgeInventory(context)
          : _otherPages[_currentIndex],
      floatingActionButton: (_currentIndex == 1 && _selectedUid == _myUid)
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddItemScreen()),
              ),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Messages', 
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.kitchen),
            label: 'Fridge',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Grocery',
          ),
        ],
      ),
    );
  }
    Widget _buildFridgeInventory(BuildContext context) {
    if (_myUid == null) {
      return const Center(child: CircularProgressIndicator());
    }
    //build the fridge selection dropdown options
    final options = <DropdownMenuItem<String>>[
      DropdownMenuItem(
        value: _myUid,
        child: const Text('My Fridge'),
      ),
      for (var mate in _roommates)
        DropdownMenuItem(
          value: mate.uid,
          child: Text(mate.displayName),
        ),
    ];

    return Column(
      children: [
        //select which fridge to view
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Text('View:'),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _selectedUid,
                items: options,
                onChanged: (uid) => setState(() {
                  _selectedUid = uid;
                }),
              ),
              const Spacer(),
              //sorting selector
              const Text('Sort by:'),
              const SizedBox(width: 8),
              DropdownButton<SortBy>(
                value: _sortBy,
                items: SortBy.values
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.name.capitalize()),
                        ))
                    .toList(),
                onChanged: (s) => setState(() => _sortBy = s!),
              ),
            ],
          ),
        ),

        //show fridge for selected user
        Expanded(
          child: StreamBuilder<List<FridgeItem>>(
            stream: _service
                .watchFridge(_selectedUid!),
            builder: (ctx, snap) {
              if (!snap.hasData) {
                return const Center(
                    child: CircularProgressIndicator());
              }
              var items = snap.data!;
              items.sort((a, b) {
                switch (_sortBy) {
                  case SortBy.category:
                    return a.category.compareTo(b.category);
                  case SortBy.priority:
                    return a.priority.compareTo(b.priority);
                  case SortBy.expiration:
                  default:
                    return a.expiration
                        .compareTo(b.expiration);
                }
              });

              if (items.isEmpty) {
                return const Center(
                    child: Text('No items here.'));
              }

              return ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                itemBuilder: (ctx, i) {
                  final item = items[i];
                  return FridgeItemTile(
                    item: item,
                    isOwner: _selectedUid == _myUid,
                    onEdit: (it) {
                      if (_selectedUid == _myUid) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AddItemScreen(existing: it),
                          ),
                        );
                      }
                    },
                    onDelete: (id) async {
                      if (_selectedUid == _myUid) {
                        final sure = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete?'),
                            content: const Text(
                                'This action cannot be undone.'),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(
                                        ctx, false),
                                child: const Text(
                                    'Cancel'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(
                                        ctx, true),
                                style: TextButton
                                    .styleFrom(
                                  foregroundColor:
                                      Colors.red,
                                ),
                                child: const Text(
                                    'Delete'),
                              ),
                            ],
                          ),
                        );
                        if (sure == true) {
                          await _service.deleteItem(
                              _myUid!, id);
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Deleted')),
                          );
                        }
                      }
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

//   Future<void> _confirmDelete(String id) async {
//     final sure = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete item?'),
//         content: const Text('This cannot be undone.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(true),
//             style: TextButton.styleFrom(foregroundColor: Colors.red),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//     if (sure == true) {
//       await _service.deleteItem(id);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Item deleted')),
//       );
//     }
//   }

//   Widget _buildFridgeInventory() {
//     return StreamBuilder<List<FridgeItem>>(
//       stream: _service.watchItems(),
//       builder: (context, snap) {
//         if (snap.connectionState != ConnectionState.active) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         var items = snap.data ?? [];
//         items.sort((a, b) {
//           switch (_sortBy) {
//             case SortBy.category:
//               return a.category.compareTo(b.category);
//             case SortBy.priority:
//               return a.priority.compareTo(b.priority);
//             case SortBy.expiration:
//             // ignore: unreachable_switch_default
//             default:
//               return a.expiration.compareTo(b.expiration);
//           }
//         });

//         return Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Row(
//                 children: [
//                   const Text('Sort by:'),
//                   const SizedBox(width: 8),
//                   DropdownButton<SortBy>(
//                     value: _sortBy,
//                     items: SortBy.values.map((s) {
//                       return DropdownMenuItem(
//                         value: s,
//                         child: Text(s.name.capitalize()),
//                       );
//                     }).toList(),
//                     onChanged: (v) {
//                       if (v != null) setState(() => _sortBy = v);
//                     },
//                   ),
//                   const Spacer(),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: ListView.builder(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 itemCount: items.length,
//                 itemBuilder: (context, i) {
//                   final item = items[i];
//                   return FridgeItemTile(
//                     item: item,
//                     onEdit: (it) => Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => AddItemScreen(existing: it),
//                       ),
//                     ),
//                     onDelete: (id) => _confirmDelete(id),
//                   );
//                 },
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }