import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/basket.dart';
import '../state/inventory.dart';
import '../widgets/shared.dart';

class Detail extends StatelessWidget {
  final Product product;
  const Detail({super.key, required this.product});
  @override
  Widget build(BuildContext context) {
    final basket = BasketScope.of(context);
    final inventory = InventoryScope.of(context);
    final product = inventory.find(this.product.id);
    if (product == null)
      return Scaffold(
        appBar: AppBar(title: const Text('Ürün detayı')),
        body: const Center(child: Text('Bu ürün artık katalogda yok.')),
      );
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      appBar: header(context, 'Ürün detayı'),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SizedBox(
            height: (width - 36).clamp(120.0, 410.0).toDouble(),
            child: Photo(product),
          ),
          const SizedBox(height: 16),
          Text(
            product.category,
            style: TextStyle(
              color: brandColor(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(product.name, style: titleStyleOf(context)),
          const SizedBox(height: 8),
          Text(
            product.stock == 0 ? 'Stokta yok' : 'Stokta ${product.stock} adet',
          ),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => inventory.toggleFavorite(product.id),
                icon: Icon(
                  inventory.isFavorite(product.id)
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                label: Text(
                  inventory.isFavorite(product.id)
                      ? 'Favorilerde'
                      : 'Favorilere ekle',
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => toggleComparison(context, product),
                icon: const Icon(Icons.compare_arrows),
                label: Text(
                  inventory.isCompared(product.id)
                      ? 'Karşılaştırmadan çıkar'
                      : 'Karşılaştır',
                ),
              ),
              if (inventory.comparison.length == 2)
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/compare'),
                  child: const Text('Karşılaştırmayı aç'),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(product.tagline, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 7,
            runSpacing: 6,
            children: [
              for (final e in product.specs.entries) Chip(label: Text(e.value)),
            ],
          ),
          const SizedBox(height: 12),
          Text(product.description, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 20),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(tl(product.price), style: titleStyleOf(context)),
                ),
              ),
              FilledButton.icon(
                onPressed: product.stock <= (basket.items[product] ?? 0)
                    ? null
                    : () => addToBasket(context, product),
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(
                  product.stock == 0
                      ? 'Stokta yok'
                      : basket.items.containsKey(product)
                      ? 'Sepette · ${basket.items[product]} adet'
                      : 'Sepete ekle',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
