import 'item.dart';

// ---------- My personal rules (student ID 202400343) ----------
// Rule A: last digit 3 -> Soon threshold = 5 days
const int soonThreshold = 5;
// Rule B: second-to-last digit 4 (even) -> sort by expiry date
// Rule C: sum of digits 18, 18 % 3 = 0 -> extra field = Price
const String currency = 'USD';
const int maxNameLength = 40;

/// Keep only year, month and day (no hours).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Number of calendar days from [today] until [expiry].
/// UTC is used so that daylight saving time does not change the result.
int daysLeft(DateTime expiry, DateTime today) {
  final e = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}

/// Status rule: < 0 Expired, 0..threshold Soon, above threshold OK.
String statusFor(int days) {
  if (days < 0) return 'Expired';
  if (days <= soonThreshold) return 'Soon';
  return 'OK';
}

/// Text shown in the list, e.g. "in 3 days", "today", "2 days ago".
String daysText(int days) {
  if (days == 0) return 'today';
  if (days == 1) return 'in 1 day';
  if (days > 1) return 'in $days days';
  if (days == -1) return '1 day ago';
  return '${-days} days ago';
}

/// Price shown with two decimals and the currency, e.g. "3.50 USD".
String formatPrice(double price) => '${price.toStringAsFixed(2)} $currency';

/// Date shown as dd/mm/yyyy.
String formatDate(DateTime d) {
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  return '$dd/$mm/${d.year}';
}

/// Sort rule B (by expiry date): fewest days left first,
/// items with the same days left in A-Z name order.
/// Returns a new sorted list (the original list is not changed).
List<PantryItem> sortItems(List<PantryItem> items, DateTime today) {
  final sorted = List<PantryItem>.from(items);
  sorted.sort((a, b) {
    final byDays = daysLeft(a.expiry, today).compareTo(daysLeft(b.expiry, today));
    if (byDays != 0) return byDays;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return sorted;
}

// ---------- Form validation ----------

/// Returns an error message, or null when the name is valid.
String? validateName(String? value) {
  final name = (value ?? '').trim();
  if (name.isEmpty) return 'Name is required';
  if (name.length > maxNameLength) {
    return 'Name must be at most $maxNameLength characters';
  }
  return null;
}

/// Returns an error message, or null when the price is valid (number >= 0).
String? validatePrice(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Price is required';
  final price = double.tryParse(text);
  if (price == null || price.isNaN || price.isInfinite) {
    return 'Price must be a number';
  }
  if (price < 0) return 'Price must be 0 or more';
  return null;
}
