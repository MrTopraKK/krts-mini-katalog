import 'package:flutter/material.dart';

import 'data/catalog.dart';
import 'data/local_store.dart';
import 'models/product.dart';
import 'screens/catalog.dart';
import 'screens/detail.dart';
import 'screens/cart.dart';
import 'screens/admin.dart';
import 'screens/extras.dart';
import 'state/basket.dart';
import 'state/inventory.dart';
import 'widgets/shared.dart';

void main() => runApp(const MiniCatalog());

class MiniCatalog extends StatefulWidget {
  const MiniCatalog({super.key, this.storage});
  final LocalStore? storage;
  @override
  State<MiniCatalog> createState() => _MiniCatalogState();
}

class _MiniCatalogState extends State<MiniCatalog> {
  final basket = Basket();
  late final inventory = Inventory(
    basket,
    storage: widget.storage ?? NativeLocalStore(),
  );
  late Future<List<Product>> products = initialProducts();

  Future<List<Product>> initialProducts() async {
    final initial = await loadProducts();
    if (initial.isEmpty) throw StateError('Boş başlangıç kataloğu');
    await inventory.load(initial);
    return inventory.products;
  }

  @override
  void dispose() {
    inventory.dispose();
    basket.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BasketScope(
    basket: basket,
    child: InventoryScope(
      inventory: inventory,
      child: AnimatedBuilder(
        animation: inventory,
        builder: (context, _) => MaterialApp(
          title: 'KRTS Group • Mini Katalog Uygulaması',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: paper,
            colorScheme: ColorScheme.fromSeed(seedColor: accent)
                .copyWith(primary: accent, surface: paper),
            appBarTheme: const AppBarTheme(
              backgroundColor: paper,
              surfaceTintColor: Colors.transparent,
              centerTitle: false,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF18181D),
            colorScheme: ColorScheme.fromSeed(
              seedColor: accent,
              brightness: Brightness.dark,
            ).copyWith(surface: const Color(0xFF24242A)),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF18181D),
              centerTitle: false,
              surfaceTintColor: Colors.transparent,
            ),
          ),
          themeMode: inventory.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: FutureBuilder<List<Product>>(
            future: products,
            builder: (c, s) {
              if (s.hasError) {
                return Scaffold(
                  body: Center(
                    child: OutlinedButton(
                      onPressed: () =>
                          setState(() => products = initialProducts()),
                      child: const Text('Katalog yüklenemedi. Tekrar dene'),
                    ),
                  ),
                );
              }
              if (!s.hasData) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              return Home(products: s.data!);
            },
          ),
          onGenerateRoute: (settings) {
            final args = settings.arguments;
            final Widget page;
            if (settings.name == '/catalog' && args is List<Product>) {
              page = Catalog(products: args);
            } else if (settings.name == '/product' && args is Product) {
              page = Detail(product: args);
            } else if (settings.name == '/cart') {
              page = const Cart();
            } else if (settings.name == '/admin') {
              page = const AdminGate();
            } else if (settings.name == '/favorites') {
              page = const Favorites();
            } else if (settings.name == '/orders') {
              page = const OrderHistory();
            } else if (settings.name == '/compare') {
              page = const CompareProducts();
            } else {
              page = const Scaffold(
                appBar: null,
                body: Center(child: Text('Sayfa bulunamadı')),
              );
            }
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => page,
            );
          },
        ),
      ),
    ),
  );
}
