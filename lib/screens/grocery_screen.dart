import 'package:flutter/material.dart';
import '../models/grocery_item.dart';
import '../services/grocery_service.dart';
import '../services/user_service.dart';
import '../models/user_profile.dart';

class GroceryListScreen extends StatefulWidget {
  const GroceryListScreen({super.key});

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

class _GroceryListScreenState extends State<GroceryListScreen> {
  final _service    = GroceryService();
  final _searchCtrl = TextEditingController();
  String _search    = '';
  final _userSvc    = UserService();

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() {
        _search = _searchCtrl.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddDialog(String aptId) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String?>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add Item'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Item name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isNotEmpty) Navigator.pop(c, text);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (name != null) {
      await _service.addItem(aptId, name);
      setState(() {}); // in case the stream lags
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item added')),
      );
    }
  }

  Future<void> _confirmDelete(String aptId, String id) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this item?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await _service.deleteItem(aptId, id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile>(
      stream: _userSvc.watchMyProfile(),
      builder: (ctx, profSnap) {
        if (profSnap.hasError) {
          return Center(child: Text('Error: ${profSnap.error}'));
        }
        if (!profSnap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final profile = profSnap.data!;
        final aptId = profile.apartmentId;
        if (aptId == null || aptId.isEmpty) {
          return Center(
            child: Text(
              'You haven’t joined an apartment yet.\n'
              'Go to Profile Settings to enter an Apartment ID.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          );
        }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => _searchCtrl.clear(),
                  )
                : null,
              border: const OutlineInputBorder(),
            ),
          ),
        ),

        Expanded(
          child: StreamBuilder<List<GroceryItem>>(
            stream: _service.watchItems(aptId),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.active) {
                return const Center(child: CircularProgressIndicator());
              }
              var items = snapshot.data ?? [];
              if (_search.isNotEmpty) {
                items = items
                  .where((i) => i.name.toLowerCase().contains(_search))
                  .toList();
              }
              
              items.sort((a, b) {
                if (a.completed == b.completed) return 0;
                return a.completed ? 1 : -1;
              });

              if (items.isEmpty) {
                return const Center(child: Text('No items'));
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemCount: items.length,
                itemBuilder: (context, i) { //or (__, i)
                  final item = items[i];
                  return ListTile(
                    leading: Checkbox(
                      value: item.completed,
                      onChanged: (_) => _service.toggleCompleted(aptId, item),
                    ),
                    title: Text(item.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _confirmDelete(aptId, item.id),
                    ), 
                  );
                },
              );
            },
          ),
        ),

        SafeArea(
          child: ListTile(
            leading: const Icon(Icons.add),
            title: const Text('add item'),
            onTap: () => _showAddDialog(aptId),
          ),
        ),
      ],
    );
      },
    );
  }
}
