import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/fridge_item.dart';
import '../services/fridge_service.dart';

class AddItemScreen extends StatefulWidget {
  final FridgeItem? existing;
  const AddItemScreen({this.existing, super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  DateTime _exp = DateTime.now();
  String _category = 'Dairy';
  int _priority = 2;

  bool _saved = false;
  final _service = FridgeService();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _nameCtrl.text = e.name;
      _qtyCtrl.text = e.quantity.toString();
      _exp = e.expiration;
      _category = e.category;
      _priority = e.priority;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveItem() async {
    if (_saved) return;
    if (!_formKey.currentState!.validate()) return;

    final item = FridgeItem(
      id: widget.existing?.id ?? '',
      name: _nameCtrl.text.trim(),
      expiration: _exp,
      quantity: int.parse(_qtyCtrl.text.trim()),
      category: _category,
      priority: _priority,
    );

    if (widget.existing == null) {
      await _service.addItem(item);
    } else {
      await _service.updateItem(item);
    }

    setState(() {
      _saved = true;
    });
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat.yMd();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Item' : 'Edit Item'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            if (_saved)
                const Text(
                  'Item saved successfully!',
                  style: TextStyle(color: Colors.green),
                ),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Item Name'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
              enabled: !_saved,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _qtyCtrl,
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  int.tryParse(v ?? '') == null ? 'Enter a number' : null, enabled: !_saved,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Expiry:'),
                const SizedBox(width: 8),
                Text(fmt.format(_exp)),
                const Spacer(),
                TextButton(
                  onPressed: _saved
                    ? null : () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _exp,
                      firstDate: DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (d != null) setState(() => _exp = d);
                  },
                  child: const Text('Select'),
                )
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              items: ['Dairy','Fruit','Meat','Vegetable','Other']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: _saved ? null : (v) { if (v != null) setState(() => _category = v);},
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _priority,
              items: [
                DropdownMenuItem(value: 1, child: Text('High Priority')),
                DropdownMenuItem(value: 2, child: Text('Normal Priority')),
                DropdownMenuItem(value: 3, child: Text('Low Priority')),
              ],
              onChanged: _saved ? null : (v) { if (v != null) setState(() => _priority = v);},
              decoration: const InputDecoration(labelText: 'Priority'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_saved) ? null : _saveItem,
              child : Text(widget.existing == null ? 'Add' : 'Save'),
            )
          ]),
        ),
      ),
    );
  }
}
