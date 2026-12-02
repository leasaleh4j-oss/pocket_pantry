import 'package:flutter/material.dart';

import '../item.dart';
import '../rules.dart';
import '../status_label.dart';
import '../storage.dart';
import 'detail_screen.dart';
import 'form_screen.dart';

/// Main screen: the sorted list of items.
class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  List<PantryItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Read the items from the phone and sort them (rule B).
  Future<void> _load() async {
    final items = await Storage.loadItems();
    if (!mounted) return;
    setState(() {
      _items = sortItems(items, DateTime.now());
      _loading = false;
    });
  }

  Future<void> _openAdd() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FormScreen()),
    );
    _load();
  }

  Future<void> _openDetail(PantryItem item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(item: item)),
    );
    _load();
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return const Center(
        child: Text('Your pantry is empty', style: TextStyle(fontSize: 18)),
      );
    }

    final today = DateTime.now();
    return ListView.separated(
      itemCount: _items.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = _items[index];
        final days = daysLeft(item.expiry, today);
        return ListTile(
          title: Text(item.name),
          subtitle: Text('${daysText(days)}  •  ${formatPrice(item.price)}'),
          trailing: StatusLabel(statusFor(days)),
          onTap: () => _openDetail(item),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${_items.length})')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
