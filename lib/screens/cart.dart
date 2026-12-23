import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/basket.dart';
import '../state/inventory.dart';
import '../widgets/shared.dart';

class Cart extends StatelessWidget {
  const Cart({super.key});

  Future<void> checkout(BuildContext context, Basket basket) async {
    final inventory = InventoryScope.of(context);
    if (basket.count == 0) return;
    final count = basket.count;
    final total = basket.total;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Demo siparişi onayla'),
        content: Text(
          '$count ürün / ${tl(total)}\n\nGerçek ödeme alınmayacak ve sipariş dışarıya gönderilmeyecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final order = inventory.checkout();
    if (order == null) {
      notifyUser(context, 'Stok veya fiyat değişti. Sepeti tekrar kontrol et.');
      return;
    }
    await inventory.flush();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.check_circle_outline, color: accent, size: 44),
        title: const Text('Demo sipariş tamamlandı'),
        content: Text(
          'Sipariş #${order.id}: ${order.count} ürün, ${tl(order.total)}. Ödeme alınmadı. ${inventory.storageError == null ? 'Sipariş geçmişine eklendi.' : 'Yerel kayıt başarısız; uygulamayı kapatmadan kaydı tekrar dene.'}',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final basket = BasketScope.of(context);
    final products = basket.items.keys.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('Sepetim (${basket.count})'),
        actions: [
          if (products.isNotEmpty)
            TextButton(onPressed: basket.clear, child: const Text('Boşalt')),
        ],
      ),
      bottomNavigationBar: mainNavigation(context, 4),
      body: SafeArea(
        child: products.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: accent,
                    ),
                    const SizedBox(height: 20),
                    Text('Sepetin boş', style: titleStyleOf(context)),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Geri dön'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: products.length,
                      itemBuilder: (c, i) {
                        final p = products[i];
                        final n = basket.items[p]!;
                        return Card(
                          color: tileSurface(context),
                          elevation: 0,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                SizedBox.square(dimension: 78, child: Photo(p)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        tl(p.price * n),
                                        style: TextStyle(
                                          color: brandColor(context),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          IconButton(
                                            tooltip: 'Azalt',
                                            onPressed: () =>
                                                basket.change(p, -1),
                                            icon: Icon(
                                              n == 1
                                                  ? Icons.delete_outline
                                                  : Icons.remove,
                                            ),
                                          ),
                                          Text('$n'),
                                          IconButton(
                                            tooltip: 'Artır',
                                            onPressed: n >= p.stock
                                                ? null
                                                : () => basket.change(p, 1),
                                            icon: const Icon(Icons.add),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    color: tileSurface(context),
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Toplam', style: titleStyleOf(context)),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  tl(basket.total),
                                  style: titleStyleOf(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text('Sepet simülasyonudur. Ödeme alınmaz.'),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => checkout(context, basket),
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Siparişi tamamla'),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.popUntil(
                            context,
                            (r) => r.settings.name == '/catalog' || r.isFirst,
                          ),
                          child: const Text('Alışverişe devam et'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
