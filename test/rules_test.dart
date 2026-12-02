import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/item.dart';
import 'package:pocket_pantry/rules.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  PantryItem item(String name, int daysFromToday) => PantryItem(
        id: name,
        name: name,
        expiry: today.add(Duration(days: daysFromToday)),
        price: 1,
      );

  group('Status rule (threshold = 5 days)', () {
    test('-1 day left is Expired', () {
      expect(statusFor(-1), 'Expired');
    });

    test('0 days left is Soon', () {
      expect(statusFor(0), 'Soon');
    });

    test('5 days left (my threshold) is Soon', () {
      expect(statusFor(5), 'Soon');
    });

    test('6 days left (threshold + 1) is OK', () {
      expect(statusFor(6), 'OK');
    });

    test('daysLeft counts calendar days', () {
      expect(daysLeft(DateTime(2026, 12, 1), today), -1);
      expect(daysLeft(DateTime(2026, 12, 2, 23, 59), today), 0);
      expect(daysLeft(DateTime(2026, 12, 7), today), 5);
      expect(daysLeft(DateTime(2026, 12, 8), today), 6);
    });
  });

  group('Sort rule (by expiry date)', () {
    test('fewest days left comes first', () {
      final sorted = sortItems([item('Milk', 10), item('Eggs', -2), item('Bread', 3)], today);
      expect(sorted.map((i) => i.name).toList(), ['Eggs', 'Bread', 'Milk']);
    });

    test('same days left are sorted A-Z by name (tie-break)', () {
      final sorted = sortItems(
          [item('Yogurt', 2), item('apple', 2), item('Cheese', 2), item('Butter', 1)], today);
      expect(sorted.map((i) => i.name).toList(), ['Butter', 'apple', 'Cheese', 'Yogurt']);
    });
  });

  group('Texts and validation', () {
    test('days text', () {
      expect(daysText(3), 'in 3 days');
      expect(daysText(1), 'in 1 day');
      expect(daysText(0), 'today');
      expect(daysText(-2), '2 days ago');
    });

    test('price is shown with two decimals and the currency', () {
      expect(formatPrice(3.5), '3.50 USD');
    });

    test('price validation', () {
      expect(validatePrice(''), isNotNull);
      expect(validatePrice('abc'), isNotNull);
      expect(validatePrice('-1'), isNotNull);
      expect(validatePrice('0'), isNull);
      expect(validatePrice('3.50'), isNull);
    });

    test('name validation', () {
      expect(validateName(''), isNotNull);
      expect(validateName('a' * 41), isNotNull);
      expect(validateName('a' * 40), isNull);
    });
  });
}
