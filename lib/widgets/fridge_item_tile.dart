import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/fridge_item.dart';

typedef OnEdit = void Function(FridgeItem);
typedef OnDelete = void Function(String);

class FridgeItemTile extends StatelessWidget {
  final FridgeItem item;
  final OnEdit onEdit;
  final OnDelete onDelete;
  final bool isOwner;

  const FridgeItemTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.isOwner,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat.yMd();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(item.name),
        subtitle: Text(
          'Exp. ${fmt.format(item.expiration)} • Qty: ${item.quantity} • ${item.category}',
        ),
        trailing: isOwner ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => onEdit(item),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => onDelete(item.id),
            ),
          ],
        ) : null,
      ),
    );
  }
}
