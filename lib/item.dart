/// One food item in the pantry.
class PantryItem {
  final String id;
  final String name;
  final DateTime expiry; // only the date part is used
  final double price; // my extra field (rule C)
  final String barcode; // optional, can be empty

  PantryItem({
    required this.id,
    required this.name,
    required this.expiry,
    required this.price,
    this.barcode = '',
  });

  // Convert to a Map so it can be saved as JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiry': expiry.toIso8601String(),
        'price': price,
        'barcode': barcode,
      };

  // Build an item back from the saved JSON Map.
  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiry: DateTime.parse(json['expiry'] as String),
        price: (json['price'] as num).toDouble(),
        barcode: (json['barcode'] ?? '') as String,
      );
}
