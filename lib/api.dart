import 'dart:convert';

import 'package:http/http.dart' as http;

/// Looks up a barcode on Open Food Facts.
/// Returns the product name, or null when the product is not found.
/// Throws an exception when there is no internet or the request fails.
Future<String?> fetchProductName(String barcode) async {
  final url = Uri.parse(
    'https://world.openfoodfacts.org/api/v2/product/'
    '${Uri.encodeComponent(barcode)}.json?fields=product_name',
  );

  final response = await http.get(
    url,
    headers: {'User-Agent': 'PocketPantry/1.0 (GIN528 student project)'},
  ).timeout(const Duration(seconds: 10));

  // Open Food Facts answers 404 when it does not know the barcode.
  if (response.statusCode == 404) return null;
  if (response.statusCode != 200) {
    throw Exception('Server error ${response.statusCode}');
  }

  final data = jsonDecode(response.body);
  // status 0 means "product not found"
  if (data is! Map || data['status'] != 1) return null;

  final product = data['product'];
  final name = product is Map ? product['product_name'] : null;
  if (name is! String || name.trim().isEmpty) return null;
  return name.trim();
}
