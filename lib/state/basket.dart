import 'package:flutter/material.dart';

import '../models/product.dart';

class Basket extends ChangeNotifier {
  final Map<Product, int> _items = {};
  Map<Product, int> get items => Map.unmodifiable(_items);
  int get count => _items.values.fold(0, (a, b) => a + b);
  int get total => _items.entries.fold(0, (a, b) => a + b.key.price * b.value);
  bool change(Product p, int delta) {
    final quantity = (_items[p] ?? 0) + delta;
    if (delta > 0 && quantity > p.stock) return false;
    if (quantity <= 0) {
      _items.remove(p);
    } else {
      _items[p] = quantity;
    }
    notifyListeners();
    return true;
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  // Katalog düzenlenirse sepette eski fiyat veya silinmiş ürün kalmasın.
  void syncProduct(Product previous, Product? replacement) {
    final quantity = _items.remove(previous);
    if (quantity == null) return;
    if (replacement != null && replacement.stock > 0) {
      _items[replacement] = quantity.clamp(0, replacement.stock).toInt();
    }
    notifyListeners();
  }

  void restore(List<Product> products, Map<String, dynamic> quantities) {
    _items.clear();
    for (final product in products) {
      final quantity = quantities[product.id.toString()];
      if (quantity is int && quantity > 0 && product.stock > 0) {
        _items[product] = quantity.clamp(0, product.stock).toInt();
      }
    }
    notifyListeners();
  }
}

class BasketScope extends InheritedNotifier<Basket> {
  const BasketScope({super.key, required Basket basket, required super.child})
    : super(notifier: basket);
  static Basket of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<BasketScope>()!.notifier!;
}
