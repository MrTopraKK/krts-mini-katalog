import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../state/inventory.dart';
import '../widgets/shared.dart';
import 'extras.dart';

/// Demo access gate, not production authentication.
class AdminGate extends StatefulWidget {
  const AdminGate({super.key});
  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  final pin = TextEditingController();
  bool unlocked = false;
  String? error;
  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  void login() {
    if (pin.text.trim() != '1234') {
      setState(() => error = 'Demo PIN yanlış.');
      return;
    }
    pin.clear();
    setState(() {
      unlocked = true;
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) => unlocked
      ? Admin(
          onLogout: () => setState(() {
            unlocked = false;
            error = null;
          }),
        )
      : Scaffold(
          appBar: AppBar(title: const Text('Yönetici girişi')),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.admin_panel_settings_outlined,
                        size: 64,
                        color: brandColor(context),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'KRTS Group yönetimi',
                        textAlign: TextAlign.center,
                        style: titleStyleOf(context),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Eğitim amaçlı yerel yönetici girişi. Demo PIN: 1234. Gerçek hesap güvenliği sağlamaz.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        key: const ValueKey('admin-pin'),
                        controller: pin,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        maxLength: 4,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onSubmitted: (_) => login(),
                        decoration: InputDecoration(
                          labelText: 'Yönetici PIN',
                          errorText: error,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: login,
                        child: const Text('Giriş yap'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
}

class Admin extends StatelessWidget {
  const Admin({super.key, required this.onLogout});
  final VoidCallback onLogout;

  Future<void> edit(
    BuildContext context,
    Inventory inventory, [
    Product? product,
  ]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductEditor(inventory: inventory, product: product),
      ),
    );
    if (saved == true && context.mounted) {
      notifyUser(
        context,
        product == null ? 'Ürün eklendi.' : 'Ürün güncellendi.',
      );
    }
  }

  Future<void> remove(
    BuildContext context,
    Inventory inventory,
    Product p,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Ürünü sil?'),
        content: Text('${p.name} katalogdan ve varsa sepetten kaldırılacak.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      inventory.remove(p);
      notifyUser(context, 'Ürün silindi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventory = InventoryScope.of(context);
    final products = inventory.products;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yönetici paneli'),
        actions: [
          IconButton(
            tooltip: 'Çıkış yap',
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('${products.length} ürün', style: titleStyleOf(context)),
                  const SizedBox(height: 6),
                  Text(
                    'Demo yönetim alanı · ${inventory.totalStock} adet stok',
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => edit(context, inventory),
                    icon: const Icon(Icons.add),
                    label: const Text('Yeni ürün ekle'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const AdminStats(),
                      ),
                    ),
                    icon: const Icon(Icons.bar_chart),
                    label: const Text('İstatistikler'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: products.isEmpty
                  ? const Center(
                      child: Text('Henüz ürün yok. Yeni ürün ekleyebilirsin.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      itemCount: products.length,
                      itemBuilder: (c, i) {
                        final product = products[i];
                        return Card(
                          key: ValueKey('admin-${product.id}'),
                          color: tileSurface(context),
                          elevation: 0,
                          child: ListTile(
                            leading: SizedBox.square(
                              dimension: 54,
                              child: Photo(product),
                            ),
                            title: Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${product.category} · ${tl(product.price)}\nStok: ${product.stock} adet',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Düzenle: ${product.name}',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      edit(context, inventory, product),
                                ),
                                IconButton(
                                  tooltip: 'Sil: ${product.name}',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () =>
                                      remove(context, inventory, product),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminStats extends StatelessWidget {
  const AdminStats({super.key});
  Widget metric(BuildContext c, IconData icon, String label, String value) =>
      Card(
        color: tileSurface(c),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: brandColor(c)),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: titleStyleOf(c)),
              ),
              Text(label),
            ],
          ),
        ),
      );
  @override
  Widget build(BuildContext context) {
    final inventory = InventoryScope.of(context);
    final categories = <String, int>{};
    for (final p in inventory.products) {
      categories.update(
        p.category,
        (n) => n + p.stock,
        ifAbsent: () => p.stock,
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Yönetici istatistikleri')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Mağaza özeti', style: titleStyleOf(context)),
            const Text('Tüm tutarlar demo siparişlere aittir.'),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width >= 650 ? 3 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.25,
              children: [
                metric(
                  context,
                  Icons.inventory_2_outlined,
                  'Ürün çeşidi',
                  '${inventory.products.length}',
                ),
                metric(
                  context,
                  Icons.warehouse_outlined,
                  'Toplam stok',
                  '${inventory.totalStock}',
                ),
                metric(
                  context,
                  Icons.warning_amber,
                  'Az stok (≤3)',
                  '${inventory.lowStock}',
                ),
                metric(
                  context,
                  Icons.receipt_long,
                  'Demo sipariş',
                  '${inventory.orders.length}',
                ),
                metric(
                  context,
                  Icons.shopping_bag_outlined,
                  'Satılan adet (demo)',
                  '${inventory.soldCount}',
                ),
                metric(
                  context,
                  Icons.payments_outlined,
                  'Demo sipariş tutarı',
                  tl(inventory.salesTotal),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Kategori bazında stok',
              style: titleStyleOf(context).copyWith(fontSize: 20),
            ),
            for (final e in categories.entries)
              ListTile(
                dense: true,
                title: Text(e.key),
                subtitle: LinearProgressIndicator(
                  value: inventory.totalStock == 0
                      ? 0
                      : e.value / inventory.totalStock,
                ),
                trailing: Text('${e.value} adet'),
              ),
            const SizedBox(height: 12),
            Text(
              'Son demo siparişler',
              style: titleStyleOf(context).copyWith(fontSize: 20),
            ),
            if (inventory.orders.isEmpty)
              const ListTile(title: Text('Henüz sipariş yok.')),
            for (final order in inventory.orders.take(5))
              ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text('Sipariş #${order.id} · ${order.count} adet'),
                subtitle: Text(dateLabel(order.createdAt)),
                trailing: Text(tl(order.total)),
              ),
          ],
        ),
      ),
    );
  }
}

class ProductEditor extends StatefulWidget {
  const ProductEditor({super.key, required this.inventory, this.product});
  final Inventory inventory;
  final Product? product;

  @override
  State<ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<ProductEditor> {
  static const categories = [
    'Telefon',
    'Bilgisayar',
    'Tablet',
    'Saat',
    'Gözlük',
    'Ses',
  ];
  final formKey = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.product?.name ?? '');
  late final price = TextEditingController(
    text: widget.product?.price.toString() ?? '',
  );
  late final stock = TextEditingController(
    text: widget.product?.stock.toString() ?? '10',
  );
  late final description = TextEditingController(
    text: widget.product?.description ?? '',
  );
  late final tagline = TextEditingController(
    text: widget.product?.tagline ?? '',
  );
  late String category = widget.product?.category ?? categories.first;
  late String image = widget.product?.image ?? '';

  @override
  void dispose() {
    name.dispose();
    price.dispose();
    stock.dispose();
    description.dispose();
    tagline.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    final existing = widget.product;
    widget.inventory.save(
      Product(
        existing?.id ?? widget.inventory.nextId(),
        name.text.trim(),
        description.text.trim(),
        image,
        tagline.text.trim(),
        int.parse(price.text.trim()),
        existing?.specs ?? const {},
        selectedCategory: category,
        stock: int.parse(stock.text.trim()),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.inventory.images;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Yeni ürün' : 'Ürünü düzenle'),
      ),
      body: SafeArea(
        child: Form(
          key: formKey,
          child: ListView(
            key: const ValueKey('admin-editor-list'),
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                key: const ValueKey('admin-name'),
                controller: name,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Ürün adı',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Ürün adı gerekli.'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final item in categories)
                    DropdownMenuItem(value: item, child: Text(item)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => category = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('admin-price'),
                controller: price,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Fiyat (TL)',
                  prefixText: '₺ ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final amount = int.tryParse(value ?? '');
                  return amount == null || amount <= 0 || amount > 9999999
                      ? '1–9999999 arasında bir tam sayı gir.'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('admin-stock'),
                controller: stock,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Stok adedi',
                  helperText: '0 ise ürün sepete eklenemez.',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final amount = int.tryParse(value ?? '');
                  return amount == null || amount < 0 || amount > 999999
                      ? '0–999999 arası adet gir.'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: tagline,
                decoration: const InputDecoration(
                  labelText: 'Kısa açıklama (isteğe bağlı)',
                  border: OutlineInputBorder(),
                ),
                maxLength: 100,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: description,
                decoration: const InputDecoration(
                  labelText: 'Ürün açıklaması',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                maxLength: 1500,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: image,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Katalog görseli',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Görselsiz (ürün simgesi)'),
                  ),
                  for (final entry in images.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => image = value);
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 128,
                child: Photo(
                  Product(0, 'Önizleme', '', image, '', 1, const {}),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: save,
                icon: const Icon(Icons.check),
                label: const Text('Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
