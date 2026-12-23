import 'dart:collection';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/local_store.dart';
import '../data/legacy_product_text.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'basket.dart';

/// Single source of truth: products, stock, basket, preferences and demo orders.
class Inventory extends ChangeNotifier {
  Inventory(this.basket, {this.storage}) {
    basket.addListener(_basketChanged);
  }
  final Basket basket;
  final LocalStore? storage;
  final List<Product> _products = [];
  late final List<Product> products = UnmodifiableListView(_products);
  final Map<String, String> _images = {};
  Map<String, String> get images => Map.unmodifiable(_images);
  final Set<int> _favorites = {};
  final List<int> _comparison = [];
  final List<DemoOrder> _orders = [];
  List<DemoOrder> get orders => List.unmodifiable(_orders);
  List<Product> get favorites =>
      products.where((p) => _favorites.contains(p.id)).toList();
  List<Product> get comparison =>
      _comparison.map(find).whereType<Product>().toList();
  bool darkMode = false;
  bool _loading = false, _disposed = false, _storageAvailable = true;
  String? storageError;
  int _nextId = 1, _nextOrder = 1;
  Future<void> _pending = Future.value();

  Product? find(int id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  int get totalStock => products.fold(0, (sum, p) => sum + p.stock);
  int get lowStock => products.where((p) => p.stock <= 3).length;
  int get salesTotal => orders.fold(0, (sum, order) => sum + order.total);
  int get soldCount => orders.fold(0, (sum, order) => sum + order.count);

  void initialize(List<Product> initialProducts) {
    _products
      ..clear()
      ..addAll(initialProducts);
    _images.clear();
    _nextId = 1;
    for (final p in initialProducts) {
      if (p.id >= _nextId) _nextId = p.id + 1;
      if (p.image.isNotEmpty) _images[p.image] = p.name;
    }
  }

  /// Load first-run data only when no saved snapshot exists; an empty saved
  /// catalogue is valid. A damaged snapshot is not silently overwritten.
  Future<void> load(List<Product> initialProducts) async {
    _loading = true;
    try {
      initialize(initialProducts);
      final String? raw;
      try {
        raw = await storage?.read();
      } on MissingPluginException {
        _storageAvailable = false;
        storageError = 'Bu platformda kalıcı kayıt kullanılamıyor.';
        return;
      }
      if (raw == null) return;
      final data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final legacy = data['version'] == 1;
      if (!legacy && data['version'] != 2)
        throw const FormatException('Desteklenmeyen kayıt sürümü');
      final baseline = {for (final p in initialProducts) p.id: p};
      final saved = (data['products'] as List).map((p) {
        final row = Map<String, dynamic>.from(p as Map);
        if (legacy) {
          row['currency'] = 'USD';
          final original = baseline[row['id']];
          final hashes = legacyProductText[row['id']];
          if (original != null && hashes != null) {
            if (legacyTextHash(row['name'] as String) == hashes.$1)
              row['name'] = original.name;
            if (legacyTextHash(row['tagline'] as String) == hashes.$2)
              row['tagline'] = original.tagline;
            if (legacyTextHash(row['description'] as String) == hashes.$3)
              row['description'] = original.description;
            // The old editor did not allow changing technical specs.
            row['specs'] = original.specs;
          }
        }
        return Product.fromJson(row);
      }).toList();
      if (saved.map((p) => p.id).toSet().length != saved.length ||
          saved.any(
            (p) =>
                p.id <= 0 ||
                p.price <= 0 ||
                p.stock < 0 ||
                p.name.trim().isEmpty,
          )) {
        throw const FormatException('Geçersiz katalog kaydı');
      }
      final savedOrders = (data['orders'] as List).map((o) {
        final row = Map<String, dynamic>.from(o as Map);
        if (legacy) {
          row['lines'] = (row['lines'] as List).map((line) {
            final entry = Map<String, dynamic>.from(line as Map);
            entry['price'] = (entry['price'] as int) * demoUsdTryRate;
            final original = baseline[entry['id']];
            final hashes = legacyProductText[entry['id']];
            if (original != null &&
                hashes != null &&
                legacyTextHash(entry['name'] as String) == hashes.$1) {
              entry['name'] = original.name;
            }
            return entry;
          }).toList();
        }
        return DemoOrder.fromJson(row);
      }).toList();
      if (savedOrders.map((o) => o.id).toSet().length != savedOrders.length ||
          savedOrders.any(
            (o) =>
                o.id <= 0 ||
                o.lines.isEmpty ||
                o.lines.any((l) => l.quantity <= 0 || l.unitPrice <= 0),
          )) {
        throw const FormatException('Geçersiz sipariş kaydı');
      }
      _products
        ..clear()
        ..addAll(saved);
      _orders
        ..clear()
        ..addAll(savedOrders);
      _favorites
        ..clear()
        ..addAll(
          (data['favorites'] as List).whereType<int>().where(
            (id) => find(id) != null,
          ),
        );
      _comparison
        ..clear()
        ..addAll(
          (data['comparison'] as List? ?? [])
              .whereType<int>()
              .where((id) => find(id) != null)
              .toSet()
              .take(2),
        );
      _nextId = data['nextId'] as int? ?? 1;
      for (final p in saved) {
        if (p.id >= _nextId) _nextId = p.id + 1;
      }
      _nextOrder = data['nextOrder'] as int? ?? 1;
      for (final o in savedOrders) {
        if (o.id >= _nextOrder) _nextOrder = o.id + 1;
      }
      if (_nextId < 1) _nextId = 1;
      if (_nextOrder < 1) _nextOrder = 1;
      darkMode = data['darkMode'] == true;
      basket.restore(
        products,
        Map<String, dynamic>.from(data['basket'] as Map),
      );
      // Save the upgraded snapshot once so subsequent launches cannot
      // convert the already-localized prices a second time.
      if (legacy) {
        _persist();
        await flush();
      }
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Map<String, dynamic> snapshot() => {
    'version': 2,
    'currency': 'TRY',
    'products': products.map((p) => p.toJson()).toList(),
    'favorites': _favorites.toList(),
    'comparison': _comparison.toList(),
    'orders': _orders.map((o) => o.toJson()).toList(),
    'darkMode': darkMode,
    'nextId': _nextId,
    'nextOrder': _nextOrder,
    'basket': {
      for (final entry in basket.items.entries)
        entry.key.id.toString(): entry.value,
    },
  };

  Future<void> flush() => _pending;

  void _persist() {
    if (storage == null || !_storageAvailable) return;
    final data = jsonEncode(snapshot());
    _pending = _pending.then((_) async {
      try {
        await storage!.write(data);
        if (storageError != null && !_disposed) {
          storageError = null;
          notifyListeners();
        }
      } catch (_) {
        if (!_disposed) {
          storageError = 'Değişiklikler cihaza kaydedilemedi. Uygulamayı kapatmadan önce tekrar deneyin.';
          notifyListeners();
        }
      }
    });
  }

  void retrySave() => _persist();

  void _basketChanged() {
    if (_loading || _disposed) return;
    _changed();
  }

  void _changed() {
    if (_disposed) return;
    notifyListeners();
    _persist();
  }

  void _mutate(void Function() change) {
    _loading = true;
    try {
      change();
    } finally {
      _loading = false;
    }
    _changed();
  }

  int nextId() => _nextId++;

  bool isFavorite(int id) => _favorites.contains(id);
  void toggleFavorite(int id) {
    if (find(id) == null) return;
    if (!_favorites.remove(id)) _favorites.add(id);
    _changed();
  }

  bool isCompared(int id) => _comparison.contains(id);
  bool toggleCompare(int id) {
    if (find(id) == null) return false;
    if (!_comparison.remove(id)) {
      if (_comparison.length >= 2) return false;
      _comparison.add(id);
    }
    _changed();
    return true;
  }

  void setDarkMode(bool value) {
    darkMode = value;
    _changed();
  }

  void save(Product product) {
    if (product.stock < 0 ||
        product.price <= 0 ||
        product.id <= 0 ||
        product.name.trim().isEmpty) {
      throw ArgumentError('Geçersiz ürün');
    }
    _mutate(() {
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index < 0) {
        _products.insert(0, product);
      } else {
        final previous = _products[index];
        _products[index] = product;
        basket.syncProduct(previous, product);
      }
      if (product.id >= _nextId) _nextId = product.id + 1;
    });
  }

  void remove(Product product) {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index < 0) return;
    _mutate(() {
      final previous = _products.removeAt(index);
      basket.syncProduct(previous, null);
      _favorites.remove(previous.id);
      _comparison.remove(previous.id);
    });
  }

  /// Validate all items before changing any stock. All changes are persisted
  /// in one snapshot (stock, order history and cleared basket).
  DemoOrder? checkout() {
    if (basket.count == 0) return null;
    final lines = <OrderLine>[];
    for (final entry in basket.items.entries) {
      final product = find(entry.key.id);
      if (product == null ||
          product.stock < entry.value ||
          product.price != entry.key.price)
        return null;
      lines.add(
        OrderLine(product.id, product.name, product.price, entry.value),
      );
    }
    final order = DemoOrder(_nextOrder, DateTime.now(), lines);
    _mutate(() {
      for (final line in lines) {
        final i = _products.indexWhere((p) => p.id == line.productId);
        _products[i] = _products[i].withStock(
          _products[i].stock - line.quantity,
        );
      }
      _nextOrder++;
      _orders.insert(0, order);
      basket.clear();
    });
    return order;
  }

  @override
  void dispose() {
    _disposed = true;
    basket.removeListener(_basketChanged);
    super.dispose();
  }
}

class InventoryScope extends InheritedNotifier<Inventory> {
  const InventoryScope({
    super.key,
    required Inventory inventory,
    required super.child,
  }) : super(notifier: inventory);
  static Inventory of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InventoryScope>()!.notifier!;
}
