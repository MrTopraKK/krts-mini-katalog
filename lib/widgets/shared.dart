import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/basket.dart';
import '../state/inventory.dart';

const accent = Color(0xFFAF1734),
    paper = Color(0xFFF7F6F3),
    ink = Color(0xFF202127);
const titleStyle = TextStyle(
  fontWeight: FontWeight.w800,
  fontSize: 25,
  letterSpacing: -.85,
  color: ink,
);

TextStyle titleStyleOf(BuildContext context) =>
    titleStyle.copyWith(color: Theme.of(context).colorScheme.onSurface);
Color tileSurface(BuildContext c) => Theme.of(c).brightness == Brightness.dark
    ? Theme.of(c).colorScheme.surface
    : Colors.white;
Color brandColor(BuildContext c) => Theme.of(c).colorScheme.primary;

void notifyUser(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
  );
}

void addToBasket(BuildContext context, Product product) {
  final added = BasketScope.of(context).change(product, 1);
  notifyUser(
    context,
    added ? '${product.name} sepete eklendi.' : 'Yeterli stok yok.',
  );
}

void toggleComparison(BuildContext context, Product product) {
  final inventory = InventoryScope.of(context);
  if (!inventory.toggleCompare(product.id)) {
    notifyUser(context, 'En fazla iki ürünü karşılaştırabilirsin.');
  }
}

Widget mainNavigation(BuildContext context, int selected) {
  final inventory = InventoryScope.of(context);
  final count = BasketScope.of(context).count;
  return NavigationBar(
    selectedIndex: selected,
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    onDestinationSelected: (index) {
      if (index == selected) return;
      final navigator = Navigator.of(context);
      navigator.popUntil((route) => route.isFirst);
      if (index == 1)
        navigator.pushNamed('/catalog', arguments: inventory.products);
      if (index == 2) navigator.pushNamed('/favorites');
      if (index == 3) navigator.pushNamed('/orders');
      if (index == 4) navigator.pushNamed('/cart');
    },
    destinations: [
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Ana sayfa',
      ),
      const NavigationDestination(
        icon: Icon(Icons.grid_view_outlined),
        selectedIcon: Icon(Icons.grid_view),
        label: 'Katalog',
      ),
      const NavigationDestination(
        icon: Icon(Icons.favorite_border),
        selectedIcon: Icon(Icons.favorite),
        label: 'Favoriler',
      ),
      const NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'Siparişler',
      ),
      NavigationDestination(
        icon: Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: const Icon(Icons.shopping_bag_outlined),
        ),
        label: 'Sepet',
      ),
    ],
  );
}

AppBar header(BuildContext c, String title) {
  final count = BasketScope.of(c).count;
  final inventory = InventoryScope.of(c);
  return AppBar(
    title: title.isEmpty
        ? Text.rich(
            TextSpan(
              text: 'KRTS ',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: brandColor(c),
                letterSpacing: -1,
              ),
              children: [
                TextSpan(
                  text: 'Group',
                  style: TextStyle(
                    color: Theme.of(c).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        : Text(title, style: titleStyleOf(c).copyWith(fontSize: 20)),
    actions: [
      if (title.isEmpty)
        IconButton(
          tooltip: inventory.darkMode ? 'Açık mod' : 'Karanlık mod',
          icon: Icon(
            inventory.darkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
          ),
          onPressed: () => inventory.setDarkMode(!inventory.darkMode),
        ),
      if (title.isEmpty || title == 'Ürün kataloğu' || title == 'Favoriler')
        IconButton(
          tooltip: 'Ürün karşılaştırma',
          onPressed: () => Navigator.pushNamed(c, '/compare'),
          icon: Badge(
            isLabelVisible: inventory.comparison.isNotEmpty,
            label: Text('${inventory.comparison.length}'),
            child: const Icon(Icons.compare_arrows),
          ),
        ),
      IconButton(
        tooltip: 'Sepet',
        onPressed: () => Navigator.pushNamed(c, '/cart'),
        icon: Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          backgroundColor: accent,
          child: const Icon(Icons.shopping_bag_outlined),
        ),
      ),
      const SizedBox(width: 10),
    ],
  );
}

class Photo extends StatelessWidget {
  final Product product;
  const Photo(this.product, {super.key});
  Widget placeholder(BuildContext c) => ColoredBox(
    color: Theme.of(c).colorScheme.surfaceContainerHighest,
    child: Center(
      child: Icon(Icons.inventory_2_outlined, color: brandColor(c), size: 36),
    ),
  );
  @override
  Widget build(BuildContext c) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: product.asset.isEmpty
        ? placeholder(c)
        : Image.asset(
            product.asset,
            width: double.infinity,
            fit: BoxFit.cover,
            semanticLabel: product.name,
            errorBuilder: (_, _, _) => placeholder(c),
          ),
  );
}

class ProductTile extends StatelessWidget {
  final Product product;
  const ProductTile(this.product, {super.key});
  @override
  Widget build(BuildContext context) {
    final inventory = InventoryScope.of(context);
    final isFavorite = inventory.isFavorite(product.id);
    final isCompared = inventory.isCompared(product.id);
    final basket = BasketScope.of(context);
    return Card(
      color: tileSurface(context),
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(21)),
      child: InkWell(
        key: ValueKey('product-${product.id}'),
        onTap: () =>
            Navigator.pushNamed(context, '/product', arguments: product),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Photo(product),
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.filledTonal(
                            visualDensity: VisualDensity.compact,
                            tooltip:
                                '${isCompared ? 'Karşılaştırmadan çıkar' : 'Karşılaştır'}: ${product.name}',
                            onPressed: () => toggleComparison(context, product),
                            icon: Icon(
                              isCompared
                                  ? Icons.check_circle
                                  : Icons.compare_arrows,
                              size: 18,
                            ),
                          ),
                          IconButton.filledTonal(
                            visualDensity: VisualDensity.compact,
                            tooltip:
                                '${isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle'}: ${product.name}',
                            onPressed: () =>
                                inventory.toggleFavorite(product.id),
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(7, 9, 3, 0),
                child: Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 7, top: 3),
                child: Text(
                  product.stock == 0 ? 'Stokta yok' : 'Stok: ${product.stock}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          tl(product.price),
                          style: TextStyle(
                            fontSize: 17,
                            color: brandColor(context),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    IconButton.filled(
                      tooltip: 'Sepete ekle: ${product.name}',
                      onPressed: product.stock <= (basket.items[product] ?? 0)
                          ? null
                          : () => addToBasket(context, product),
                      icon: const Icon(Icons.add, size: 19),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  const ProductGrid(this.products, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, b) {
      final columns = (b.maxWidth / 175).floor().clamp(1, 5).toInt();
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
        itemCount: products.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 14,
          mainAxisExtent:
              (b.maxWidth - 32 - 12 * (columns - 1)) / columns +
              114 * MediaQuery.textScalerOf(c).scale(1),
        ),
        itemBuilder: (c, i) => ProductTile(products[i]),
      );
    },
  );
}
