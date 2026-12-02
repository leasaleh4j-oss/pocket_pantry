import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('empty list shows the empty message and (0) in the title',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PocketPantryApp());
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });

  testWidgets('saved items are loaded, counted and labelled', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final items = [
      {
        'id': '1',
        'name': 'Milk',
        'expiry': today.subtract(const Duration(days: 2)).toIso8601String(),
        'price': 1.5,
        'barcode': '',
      },
      {
        'id': '2',
        'name': 'Rice',
        'expiry': today.add(const Duration(days: 30)).toIso8601String(),
        'price': 3,
        'barcode': '',
      },
    ];
    SharedPreferences.setMockInitialValues({'pantry_items': jsonEncode(items)});

    await tester.pumpWidget(const PocketPantryApp());
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (2)'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.textContaining('2 days ago'), findsOneWidget);
    expect(find.textContaining('1.50 USD'), findsOneWidget);
  });
}
