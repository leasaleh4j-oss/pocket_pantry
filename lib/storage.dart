import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'item.dart';

/// Saves the items on the phone with shared_preferences (as one JSON string),
/// so they are still there after the app is closed and opened again.
class Storage {
  static const String _key = 'pantry_items';

  static Future<List<PantryItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return [];
    final List<dynamic> list = jsonDecode(text);
    return list.map((e) => PantryItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> saveItems(List<PantryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(items.map((i) => i.toJson()).toList());
    await prefs.setString(_key, text);
  }

  static Future<void> addItem(PantryItem item) async {
    final items = await loadItems();
    items.add(item);
    await saveItems(items);
  }

  static Future<void> updateItem(PantryItem item) async {
    final items = await loadItems();
    final index = items.indexWhere((i) => i.id == item.id);
    if (index != -1) items[index] = item;
    await saveItems(items);
  }

  static Future<void> deleteItem(String id) async {
    final items = await loadItems();
    items.removeWhere((i) => i.id == id);
    await saveItems(items);
  }
}
