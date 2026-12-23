import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/inventory.dart';
import '../widgets/shared.dart';

String dateLabel(DateTime date) {
  final d = date.toLocal();
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${pad(d.day)}.${pad(d.month)}.${d.year}  ${pad(d.hour)}:${pad(d.minute)}';
}

class Favorites extends StatelessWidget {
  const Favorites({super.key});
  @override
  Widget build(BuildContext context) {
    final inventory = InventoryScope.of(context);
    final products = inventory.favorites;
    return Scaffold(
      appBar: header(context, 'Favoriler'),
      bottomNavigationBar: mainNavigation(context, 2),
      body: SafeArea(
        child: products.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 56,
                        color: brandColor(context),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Henüz favori ürün yok',
                        style: titleStyleOf(context),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Ürün kartındaki kalbe dokunarak favorilerine ekleyebilirsin.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          final nav = Navigator.of(context);
                          nav.popUntil((r) => r.isFirst);
                          nav.pushNamed(
                            '/catalog',
                            arguments: inventory.products,
                          );
                        },
                        child: const Text('Kataloğu keşfet'),
                      ),
                    ],
                  ),
                ),
              )
            : ProductGrid(products),
      ),
    );
  }
}

class OrderHistory extends StatelessWidget {
  const OrderHistory({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = InventoryScope.of(context).orders;
    return Scaffold(
      appBar: header(context, 'Siparişlerim'),
      bottomNavigationBar: mainNavigation(context, 3),
      body: SafeArea(
        child: orders.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Henüz demo siparişin yok. Sepetten bir sipariş tamamlayabilirsin.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (context, i) {
                  final order = orders[i];
                  return Card(
                    color: tileSurface(context),
                    elevation: 0,
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.check_circle_outline,
                        color: brandColor(context),
                      ),
                      title: Text(
                        'Sipariş #${order.id} · ${tl(order.total)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${dateLabel(order.createdAt)}\n${order.count} adet · Demo tamamlandı',
                      ),
                      children: [
                        for (final line in order.lines)
                          ListTile(
                            dense: true,
                            title: Text(line.name),
                            subtitle: Text(
                              '${line.quantity} × ${tl(line.unitPrice)}',
                            ),
                            trailing: Text(tl(line.total)),
                          ),
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Ödeme veya gerçek gönderim yapılmadı.'),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class CompareProducts extends StatelessWidget {
  const CompareProducts({super.key});

  Widget comparisonRow(BuildContext c, String label, String a, String b) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: brandColor(c),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(a)),
                const SizedBox(width: 12),
                Expanded(child: Text(b)),
              ],
            ),
            const Divider(),
          ],
        ),
      );

  Widget productHead(BuildContext c, Inventory inventory, Product product) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: 1, child: Photo(product)),
            const SizedBox(height: 6),
            Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: () => inventory.toggleCompare(product.id),
              icon: const Icon(Icons.close, size: 16),
              label: const Text('Çıkar'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final inventory = InventoryScope.of(context);
    final products = inventory.comparison;
    return Scaffold(
      appBar: AppBar(title: const Text('Ürün karşılaştırma')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (products.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  productHead(context, inventory, products.first),
                  if (products.length == 2) ...[
                    const SizedBox(width: 12),
                    productHead(context, inventory, products[1]),
                  ] else
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('İkinci ürün seçilmedi'),
                      ),
                    ),
                ],
              ),
            if (products.length < 2) ...[
              const SizedBox(height: 12),
              const Text(
                'Karşılaştırmak için katalogdaki iki ürünün karşılaştırma simgesine dokun.',
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () {
                  final navigator = Navigator.of(context);
                  navigator.popUntil((r) => r.isFirst);
                  navigator.pushNamed(
                    '/catalog',
                    arguments: inventory.products,
                  );
                },
                child: const Text('Ürün seç'),
              ),
            ],
            if (products.length == 2) ...[
              const SizedBox(height: 12),
              comparisonRow(
                context,
                'Fiyat',
                tl(products[0].price),
                tl(products[1].price),
              ),
              comparisonRow(
                context,
                'Kategori',
                products[0].category,
                products[1].category,
              ),
              comparisonRow(
                context,
                'Stok',
                '${products[0].stock} adet',
                '${products[1].stock} adet',
              ),
              for (final key in {
                ...products[0].specs.keys,
                ...products[1].specs.keys,
              })
                comparisonRow(
                  context,
                  key,
                  products[0].specs[key] ?? '—',
                  products[1].specs[key] ?? '—',
                ),
              comparisonRow(
                context,
                'Açıklama',
                products[0].tagline.isEmpty ? '—' : products[0].tagline,
                products[1].tagline.isEmpty ? '—' : products[1].tagline,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
