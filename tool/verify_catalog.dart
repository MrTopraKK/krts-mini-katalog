import 'dart:convert';
import 'dart:io';

import '../lib/models/product.dart';
import '../lib/models/order.dart';

/// Flutter motorunu başlatmadan yerel katalog verilerini kontrol eder.
void main() {
  final data = jsonDecode(File('assets/data/products.json').readAsStringSync());
  final products = (data['data'] as List)
      .map((row) => Product.fromJson(row as Map<String, dynamic>))
      .toList();

  if (products.length != 20 || products.map((p) => p.id).toSet().length != 20) {
    throw StateError('Katalogda 20 benzersiz ürün bulunmalıdır.');
  }

  final categories = <String, int>{};
  for (final product in products) {
    categories.update(product.category, (n) => n + 1, ifAbsent: () => 1);
    if (product.price <= 0 || product.name.trim().isEmpty) {
      throw StateError('Geçersiz ürün: ${product.id}');
    }
    if (jsonEncode(Product.fromJson(product.toJson()).toJson()) !=
        jsonEncode(product.toJson())) {
      throw StateError('JSON dönüşümü başarısız: ${product.id}');
    }
    verifyImage(product.asset);
  }
  verifyImage('assets/images/banner.png');

  final product = products.first;
  final updated = product.withStock(0);
  if (product.stock != 10 || Product.fromJson(updated.toJson()).stock != 0) {
    throw StateError('Stok dönüşümü başarısız.');
  }
  final order = DemoOrder(1, DateTime.utc(2026, 1, 1), [
    OrderLine(product.id, product.name, product.price, 2),
  ]);
  final restored = DemoOrder.fromJson(jsonDecode(jsonEncode(order.toJson())));
  if (restored.count != 2 ||
      restored.total != 2 * product.price ||
      restored.lines.single.name != product.name ||
      restored.createdAt != order.createdAt) {
    throw StateError('Sipariş verisi dönüşümü başarısız.');
  }

  const expected = {
    'Telefon': 5,
    'Bilgisayar': 5,
    'Tablet': 3,
    'Saat': 2,
    'Gözlük': 1,
    'Ses': 4,
  };
  if (categories.length != expected.length ||
      expected.entries.any((e) => categories[e.key] != e.value)) {
    throw StateError('Kategori dağılımı beklenenden farklı: $categories');
  }

  stdout.writeln('Başarılı: 20 ürün, 6 kategori, fiyatlar, JSON ve görseller.');
  stdout.writeln('Başarılı: stok ve demo sipariş JSON dönüşümü.');
  for (final entry in categories.entries) {
    stdout.writeln('${entry.key}: ${entry.value} ürün');
  }
}

void verifyImage(String path) {
  final bytes = File(path).readAsBytesSync();
  if (path.endsWith('.jpg')) {
    if (bytes.length < 4 ||
        bytes[0] != 255 ||
        bytes[1] != 216 ||
        bytes[2] != 255) {
      throw StateError('Geçersiz JPEG: $path');
    }
    return;
  }
  const signature = [137, 80, 78, 71, 13, 10, 26, 10];
  if (bytes.length <= signature.length ||
      List.generate(
        signature.length,
        (i) => bytes[i],
      ).asMap().entries.any((entry) => entry.value != signature[entry.key])) {
    throw StateError('Geçersiz PNG: $path');
  }
}
