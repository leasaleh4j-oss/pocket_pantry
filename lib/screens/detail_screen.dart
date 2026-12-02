import 'package:flutter/material.dart';

import '../item.dart';
import '../rules.dart';
import '../status_label.dart';
import '../storage.dart';
import 'form_screen.dart';

/// Shows all the fields of one item, with Edit and Delete buttons.
class DetailScreen extends StatefulWidget {
  final PantryItem item;

  const DetailScreen({super.key, required this.item});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late PantryItem _item = widget.item;

  Future<void> _edit() async {
    final updated = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(item: _item)),
    );
    if (updated != null) setState(() => _item = updated);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${_item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    // Only the Delete button removes the item.
    if (confirmed != true) return;
    await Storage.deleteItem(_item.id);
    if (!mounted) return;
    Navigator.pop(context);
  }

  Widget _row(String label, Widget value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(_item.expiry, DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _row('Name', Text(_item.name)),
          _row('Status', Align(
            alignment: Alignment.centerLeft,
            child: StatusLabel(statusFor(days)),
          )),
          _row('Expiry date', Text('${formatDate(_item.expiry)} (${daysText(days)})')),
          _row('Price', Text(formatPrice(_item.price))),
          _row('Barcode', Text(_item.barcode.isEmpty ? '-' : _item.barcode)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete),
            label: const Text('Delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
