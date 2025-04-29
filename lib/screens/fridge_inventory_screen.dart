import 'package:flutter/material.dart';
//import 'package:intl/intl.dart';
import '../models/fridge_item.dart';
import '../services/fridge_service.dart';
import '../widgets/fridge_item_tile.dart';
import 'add_item_screen.dart';
import 'message_screen.dart';
import 'grocery_screen.dart';
import 'profile_screen.dart';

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

  //bottom navigation (0 = Messages, 1 = Fridge, 2 = Grocery)
  static const List<Widget> _otherPages = [
    MessageScreen(),
    SizedBox.shrink(),
    GroceryListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final titles = ['Messages', 'Fridge Inventory', 'Grocery List'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: _currentIndex == 1
          ? _buildFridgeInventory()
          : _otherPages[_currentIndex],
      floatingActionButton: _currentIndex == 1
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

  Widget _buildFridgeInventory() {
    return StreamBuilder<List<FridgeItem>>(
      stream: _service.watchItems(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.active) {
          return const Center(child: CircularProgressIndicator());
        }
        var items = snap.data ?? [];
        items.sort((a, b) {
          switch (_sortBy) {
            case SortBy.category:
              return a.category.compareTo(b.category);
            case SortBy.priority:
              return a.priority.compareTo(b.priority);
            case SortBy.expiration:
            // ignore: unreachable_switch_default
            default:
              return a.expiration.compareTo(b.expiration);
          }
        });

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text('Sort by:'),
                  const SizedBox(width: 8),
                  DropdownButton<SortBy>(
                    value: _sortBy,
                    items: SortBy.values.map((s) {
                      return DropdownMenuItem(
                        value: s,
                        child: Text(s.name.capitalize()),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _sortBy = v);
                    },
                  ),
                  const Spacer(),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  return FridgeItemTile(
                    item: item,
                    onEdit: (it) => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddItemScreen(existing: it),
                      ),
                    ),
                    onDelete: (id) => _service.deleteItem(id),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}