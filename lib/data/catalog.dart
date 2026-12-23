import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/product.dart';

// https://wantapi.com/products.php adresinden alınan çevrimdışı eğitim verisi.
Future<List<Product>> loadProducts() async {
  final source = await rootBundle.loadString('assets/data/products.json');
  final data = jsonDecode(source)['data'] as List;
  return data.map((row) => Product.fromJson(row)).toList();
}
