import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krts_mini_katalog/main.dart';
import 'package:krts_mini_katalog/data/catalog.dart';
import 'package:krts_mini_katalog/data/local_store.dart';
import 'package:krts_mini_katalog/models/product.dart';
import 'package:krts_mini_katalog/state/basket.dart';
import 'package:krts_mini_katalog/state/inventory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('20 ürün, JSON ve görseller', () async {
    final data = await loadProducts();
    expect(data.length, 20);
    expect(data.map((p) => p.id).toSet().length, 20);
    final categoryCounts = <String, int>{};
    for (final p in data) {
      categoryCounts.update(
        p.category,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
      expect(p.price, greaterThan(0));
      expect(Product.fromJson(p.toJson()).toJson(), p.toJson());
      expect((await rootBundle.load(p.asset)).lengthInBytes, greaterThan(0));
    }
    expect(categoryCounts, {
      'Telefon': 5,
      'Bilgisayar': 5,
      'Tablet': 3,
      'Saat': 2,
      'Gözlük': 1,
      'Ses': 4,
    });
    expect(
      (await rootBundle.load('assets/images/banner.png')).lengthInBytes,
      greaterThan(0),
    );
  });
  test('Sepet miktarı, tutar ve silme', () async {
    final b = Basket();
    final p = (await loadProducts()).first;
    b.change(p, 2);
    expect(b.total, 89910);
    b.change(p, -1);
    expect(b.count, 1);
    b.change(p, -1);
    expect(b.items, isEmpty);
    b.dispose();
  });
  test('Birden fazla ürünle sepet toplamı ve temizleme', () async {
    final basket = Basket();
    final products = await loadProducts();
    basket.change(products[0], 2);
    basket.change(products[1], 1);
    expect(basket.count, 3);
    expect(basket.total, 125865);
    basket.clear();
    expect(basket.items, isEmpty);
    expect(basket.count, 0);
    expect(basket.total, 0);
    basket.dispose();
  });
  test('Yönetici ürün ekleme, düzenleme ve silme sepetle uyumlu', () async {
    final basket = Basket();
    final inventory = Inventory(basket)..initialize(await loadProducts());
    final id = inventory.nextId();
    final product = Product(
      id,
      'Demo tablet',
      '',
      '',
      '',
      100,
      const {},
      selectedCategory: 'Tablet',
    );
    inventory.save(product);
    expect(inventory.products.length, 21);
    expect(inventory.products.first.category, 'Tablet');
    expect(Product.fromJson(product.toJson()).category, 'Tablet');
    basket.change(product, 2);
    final edited = Product(
      id,
      'Demo tablet',
      '',
      '',
      '',
      125,
      const {},
      selectedCategory: 'Tablet',
    );
    inventory.save(edited);
    expect(inventory.products.length, 21);
    expect(basket.count, 2);
    expect(basket.total, 250);
    expect(basket.items.keys.single, edited);
    inventory.remove(edited);
    expect(inventory.products.length, 20);
    expect(basket.items, isEmpty);
    expect(inventory.nextId(), greaterThan(id));
    inventory.dispose();
    basket.dispose();
  });
  test('Stok, sipariş, favori, karşılaştırma ve kalıcı kayıt', () async {
    final store = MemoryLocalStore();
    final initial = await loadProducts();
    final basket = Basket();
    final inventory = Inventory(basket, storage: store);
    await inventory.load(initial);
    final p = initial.first.withStock(2);
    inventory.save(p);
    inventory.toggleFavorite(p.id);
    expect(inventory.toggleCompare(p.id), isTrue);
    expect(inventory.toggleCompare(initial[1].id), isTrue);
    expect(inventory.toggleCompare(initial[2].id), isFalse);
    inventory.setDarkMode(true);
    expect(basket.change(p, 2), isTrue);
    expect(basket.change(p, 1), isFalse);
    final order = inventory.checkout()!;
    expect(order.count, 2);
    expect(order.total, p.price * 2);
    expect(basket.count, 0);
    expect(inventory.find(p.id)!.stock, 0);
    expect(basket.change(inventory.find(p.id)!, 1), isFalse);
    expect(inventory.soldCount, 2);
    expect(inventory.salesTotal, order.total);
    expect(inventory.checkout(), isNull);
    inventory.remove(p);
    final second = initial[1].withStock(4);
    inventory.save(second);
    basket.change(second, 1);
    await inventory.flush();
    inventory.dispose();
    basket.dispose();
    final restoredBasket = Basket();
    final restored = Inventory(restoredBasket, storage: store);
    await restored.load(initial);
    expect(restored.find(p.id), isNull);
    expect(restored.find(second.id)!.stock, 4);
    expect(restored.orders.single.lines.single.name, p.name);
    expect(restored.orders.single.total, order.total);
    expect(restored.salesTotal, order.total);
    expect(restored.darkMode, isTrue);
    expect(restored.favorites, isEmpty);
    expect(restored.comparison.single.id, initial[1].id);
    expect(restoredBasket.count, 1);
    restored.toggleFavorite(initial[1].id);
    await restored.flush();
    restored.dispose();
    restoredBasket.dispose();
    final lastBasket = Basket();
    final last = Inventory(lastBasket, storage: store);
    await last.load(initial);
    expect(last.favorites.single.id, initial[1].id);
    last.dispose();
    lastBasket.dispose();
  });
  test('TRY localization and one-time legacy migration', () async {
    final initial = await loadProducts();
    final first = initial.first;
    expect(first.price, 44955);
    expect(tl(first.price), '44.955 \u20BA');
    expect(first.specs.values, contains('Titanyum'));
    final legacy = first.toJson()
      ..remove('currency')
      ..['price'] = 999
      ..['stock'] = 8
      ..['tagline'] = 'Titanium. So strong. So light. So Pro.'
      ..['description'] = 'Custom description'
      ..['specs'] = {'Material': 'Titanium'};
    final custom = initial[1].toJson()
      ..remove('currency')
      ..['id'] = 21
      ..['price'] = 123
      ..['name'] = 'Custom phone';
    final store = MemoryLocalStore()
      ..value = jsonEncode({
        'version': 1,
        'products': [legacy, custom],
        'favorites': [1],
        'comparison': [1, 21],
        'orders': [
          {
            'id': 1,
            'date': '2026-12-24T10:00:00',
            'lines': [
              {'id': 1, 'name': first.name, 'price': 999, 'quantity': 2},
            ],
          },
        ],
        'darkMode': true,
        'basket': {'1': 1},
      });
    final basket = Basket();
    final inventory = Inventory(basket, storage: store);
    await inventory.load(initial);
    expect(inventory.find(1)!.tagline, first.tagline);
    expect(inventory.find(1)!.description, 'Custom description');
    expect(inventory.find(1)!.specs, first.specs);
    expect(inventory.find(1)!.stock, 8);
    expect(inventory.find(21)!.name, 'Custom phone');
    expect(inventory.find(21)!.price, 5535);
    expect(inventory.favorites.single.id, 1);
    expect(inventory.comparison.length, 2);
    expect(inventory.darkMode, isTrue);
    expect(inventory.orders.single.total, 89910);
    expect(basket.total, 44955);
    expect(jsonDecode(store.value!)['version'], 2);
    inventory.dispose();
    basket.dispose();
    final secondBasket = Basket();
    final restored = Inventory(secondBasket, storage: store);
    await restored.load(initial);
    expect(restored.find(1)!.price, 44955);
    expect(restored.salesTotal, 89910);
    expect(secondBasket.total, 44955);
    restored.dispose();
    secondBasket.dispose();
  });

  testWidgets('Ana sayfa, filtre, detay ve sepet', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    const capture = bool.fromEnvironment('CAPTURE');
    if (capture) {
      await tester.runAsync(() async {
        final fonts = Platform.environment['FLUTTER_ROOT']!;
        Future<ByteData> read(String name) async {
          final directory = Directory(
            '$fonts/bin/cache/artifacts/material_fonts',
          );
          final file = await directory.list().where((entry) {
            return entry is File &&
                entry.uri.pathSegments.last.toLowerCase() == name.toLowerCase();
          }).first;
          return ByteData.sublistView(await (file as File).readAsBytes());
        }

        await (FontLoader('Roboto')
              ..addFont(read('Roboto-Regular.ttf'))
              ..addFont(read('Roboto-Bold.ttf')))
            .load();
        await (FontLoader(
          'MaterialIcons',
        )..addFont(read('MaterialIcons-Regular.otf'))).load();
      });
    }
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MiniCatalog(storage: MemoryLocalStore()),
      ),
    );
    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> shot(String name) async {
      await settle();
      expect(tester.takeException(), isNull);
      if (!capture) return;
      await tester.runAsync(() async {
        final node =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await node.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('screenshots').create(recursive: true);
        await File('screenshots/$name.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await settle();
    await shot('01-home');
    await tester.tap(find.text('Kataloğu keşfet'));
    await settle();
    expect(find.text('20 ürün'), findsOneWidget);
    await shot('02-catalog');
    await tester.tap(find.text('Telefon'));
    await settle();
    expect(find.text('5 ürün'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await settle();
    await tester.tap(find.text('Ürün bulunamadı · Filtreleri sıfırla'));
    await settle();
    await tester.enterText(find.byType(TextField), 'iPhone 15 Pro');
    await settle();
    expect(find.text('1 ürün'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('product-1')));
    await settle();
    expect(find.text('iPhone 15 Pro'), findsOneWidget);
    await shot('03-detail');
    await tester.tap(find.text('Sepete ekle'));
    await settle();
    await tester.pump(const Duration(seconds: 3));
    await settle();
    await tester.tap(find.byTooltip('Sepet'));
    await settle();
    await tester.tap(find.byTooltip('Artır'));
    await settle();
    expect(find.text(tl(89910)), findsNWidgets(2));
    await shot('04-cart');
    await tester.tap(find.byTooltip('Azalt'));
    await settle();
    await tester.tap(find.text('Boşalt'));
    await settle();
    expect(find.text('Sepetin boş'), findsOneWidget);
    await shot('05-empty');
    await tester.tap(find.text('Geri dön'));
    await settle();
    expect(find.text('Sepete ekle'), findsOneWidget);
  });

  testWidgets('Yönetici formu ve demo sipariş akışı', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MiniCatalog(storage: MemoryLocalStore()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    final adminButton = find.text('Yönetici paneli');
    Future<void> login() async {
      if (adminButton.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          adminButton,
          200,
          scrollable: find
              .descendant(
                of: find.byKey(const ValueKey('home-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
      }
      await tester.ensureVisible(adminButton);
      await tester.tap(adminButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('admin-pin')), '0000');
      await tester.tap(find.text('Giriş yap'));
      await tester.pumpAndSettle();
      expect(find.text('Demo PIN yanlış.'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('admin-pin')), '1234');
      await tester.tap(find.text('Giriş yap'));
      await tester.pumpAndSettle();
    }

    final editorScroll = find
        .descendant(
          of: find.byKey(const ValueKey('admin-editor-list')),
          matching: find.byType(Scrollable),
        )
        .first;
    await login();
    await tester.tap(find.text('Yeni ürün ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('admin-name')),
      'Test ürün',
    );
    await tester.enterText(find.byKey(const ValueKey('admin-price')), '123');
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      250,
      scrollable: editorScroll,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('21 ürün'), findsOneWidget);
    expect(find.text('Test ürün'), findsOneWidget);
    // The success SnackBar belongs to the shared ScaffoldMessenger and may
    // cover the editor's Save button during an immediate next navigation.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Düzenle: Test ürün'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('admin-price')), '150');
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      250,
      scrollable: editorScroll,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Telefon · ${tl(150)}'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();
    expect(find.text('21 ürün'), findsOneWidget);
    await tester.tap(find.byTooltip('Sepete ekle: Test ürün'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Sepet'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(tl(150)), findsNWidgets(2));
    await tester.tap(find.text('Siparişi tamamla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('Sepetim (1)'), findsOneWidget);
    await tester.tap(find.text('Siparişi tamamla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(find.text('Demo sipariş tamamlandı'), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.text('Sepetin boş'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await login();
    await tester.tap(find.byTooltip('Sil: Test ürün'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('20 ürün'), findsOneWidget);
    expect(find.text('Test ürün'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Alt menü, favoriler, karşılaştırma ve tema', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MiniCatalog(storage: MemoryLocalStore()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Karanlık mod'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favorilere ekle: iPhone 15 Pro'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Karşılaştır: iPhone 15 Pro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoriler'));
    await tester.pumpAndSettle();
    expect(find.text('iPhone 15 Pro'), findsOneWidget);
    await tester.tap(find.byTooltip('Ürün karşılaştırma'));
    await tester.pumpAndSettle();
    expect(find.text('İkinci ürün seçilmedi'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Siparişler'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Henüz demo siparişin yok'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
