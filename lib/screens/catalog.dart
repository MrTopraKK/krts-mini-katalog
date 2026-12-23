import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/inventory.dart';
import '../widgets/shared.dart';

class Home extends StatelessWidget {
  final List<Product> products;
  const Home({super.key, required this.products});
  @override
  Widget build(BuildContext c) {
    final inventory = InventoryScope.of(c);
    void open() => Navigator.pushNamed(c, '/catalog', arguments: products);
    final picks = [
      for (final cat in products.map((p) => p.category).toSet())
        products.firstWhere((p) => p.category == cat),
    ];
    return Scaffold(
      appBar: header(c, ''),
      bottomNavigationBar: mainNavigation(c, 0),
      body: SafeArea(
        child: ListView(
          key: const ValueKey('home-list'),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
          children: [
            if (inventory.storageError != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.warning_amber),
                  title: Text(inventory.storageError!),
                  trailing: IconButton(
                    tooltip: 'Kaydı tekrar dene',
                    icon: const Icon(Icons.refresh),
                    onPressed: inventory.retrySave,
                  ),
                ),
              ),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: ink,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/images/banner.png',
                    fit: BoxFit.cover,
                    semanticLabel: 'Gift Store',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Teknoloji seçkisi',
                          style: titleStyle.copyWith(
                            color: Colors.white,
                            fontSize: 28,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${products.length} ürün  •  ${picks.length} kategori',
                          style: const TextStyle(color: Color(0xFFDDDCE0)),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: open,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Kataloğu keşfet'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Öne çıkanlar',
                    style: titleStyleOf(c).copyWith(fontSize: 21),
                  ),
                ),
                TextButton(onPressed: open, child: const Text('Tümü')),
              ],
            ),
            if (picks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 22),
                child: Text(
                  'Katalog boş. Yönetici panelinden yeni ürün ekleyebilirsin.',
                ),
              )
            else
              SizedBox(
                height: 285 * MediaQuery.textScalerOf(c).scale(1),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: picks.length,
                  itemBuilder: (c, i) => Container(
                    width: 174,
                    margin: const EdgeInsets.only(right: 12),
                    child: ProductTile(picks[i]),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              label: const Text('Yönetici paneli'),
              onPressed: () => Navigator.pushNamed(c, '/admin'),
            ),
            Align(
              alignment: Alignment.center,
              child: TextButton.icon(
                icon: const Icon(Icons.info_outline, size: 18),
                label: const Text('Mini Katalog Uygulaması hakkında'),
                onPressed: () => Navigator.push(
                  c,
                  MaterialPageRoute<void>(builder: (_) => const AboutCatalog()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Catalog extends StatefulWidget {
  final List<Product> products;
  const Catalog({super.key, required this.products});
  @override
  State<Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<Catalog> {
  String query = '', category = 'Tümü';
  String sort = 'Varsayılan';
  int? minPrice, maxPrice;
  bool onlyStock = false;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  String norm(String s) =>
      s.replaceAll('İ', 'i').toLowerCase().replaceAll('ı', 'i').trim();

  Future<void> priceFilter() async {
    var low = minPrice?.toString() ?? '';
    var high = maxPrice?.toString() ?? '';
    final form = GlobalKey<FormState>();
    final result = await showDialog<List<int?>>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Fiyat aralığı (TL)'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: low,
                onChanged: (value) => low = value,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Minimum'),
                validator: (s) =>
                    s!.isNotEmpty &&
                        (int.tryParse(s) == null || int.parse(s) < 0)
                    ? 'Geçerli bir fiyat gir.'
                    : null,
              ),
              TextFormField(
                initialValue: high,
                onChanged: (value) => high = value,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Maksimum'),
                validator: (s) {
                  if (s!.isEmpty) return null;
                  final amount = int.tryParse(s);
                  return amount == null || amount < (int.tryParse(low) ?? 0)
                      ? 'Minimumdan küçük olamaz.'
                      : null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, <int?>[null, null]),
            child: const Text('Temizle'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate())
                Navigator.pop(c, <int?>[int.tryParse(low), int.tryParse(high)]);
            },
            child: const Text('Uygula'),
          ),
        ],
      ),
    );
    if (result != null && mounted)
      setState(() {
        minPrice = result[0];
        maxPrice = result[1];
      });
  }

  @override
  Widget build(BuildContext c) {
    InventoryScope.of(c);
    final categories = {'Tümü', ...widget.products.map((p) => p.category)};
    final selected = categories.contains(category) ? category : 'Tümü';
    final list = widget.products
        .where(
          (p) =>
              (selected == 'Tümü' || p.category == selected) &&
              (!onlyStock || p.stock > 0) &&
              (minPrice == null || p.price >= minPrice!) &&
              (maxPrice == null || p.price <= maxPrice!) &&
              norm(
                '${p.name} ${p.category} ${p.tagline} ${p.description} ${p.specs.keys.join(' ')} ${p.specs.values.join(' ')}',
              ).contains(norm(query)),
        )
        .toList();
    if (sort == 'Fiyat artan') list.sort((a, b) => a.price.compareTo(b.price));
    if (sort == 'Fiyat azalan') list.sort((a, b) => b.price.compareTo(a.price));
    if (sort == 'Ad A-Z')
      list.sort((a, b) => norm(a.name).compareTo(norm(b.name)));
    return Scaffold(
      appBar: header(c, 'Ürün kataloğu'),
      bottomNavigationBar: mainNavigation(c, 1),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: search,
                onChanged: (s) => setState(() => query = s),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: tileSurface(c),
                  hintText: 'Ürün veya kategori ara',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Temizle',
                          onPressed: () {
                            search.clear();
                            setState(() => query = '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
              child: Row(
                children: [
                  for (final cat in categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Text(cat),
                        selected: selected == cat,
                        selectedColor: Theme.of(c).brightness == Brightness.dark
                            ? const Color(0xFF783043)
                            : ink,
                        labelStyle: TextStyle(
                          color: selected == cat
                              ? Colors.white
                              : Theme.of(c).colorScheme.onSurface,
                        ),
                        onSelected: (_) => setState(() => category = cat),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DropdownButton<String>(
                    value: sort,
                    isDense: true,
                    underline: const SizedBox(),
                    items: [
                      for (final value in [
                        'Varsayılan',
                        'Fiyat artan',
                        'Fiyat azalan',
                        'Ad A-Z',
                      ])
                        DropdownMenuItem(value: value, child: Text(value)),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => sort = value);
                    },
                  ),
                  FilterChip(
                    label: const Text('Stokta'),
                    selected: onlyStock,
                    onSelected: (value) => setState(() => onlyStock = value),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.tune, size: 16),
                    label: Text(
                      minPrice == null && maxPrice == null
                          ? 'Fiyat'
                          : '${trNumber(minPrice ?? 0)}–${maxPrice == null ? '∞' : trNumber(maxPrice!)} TL',
                    ),
                    onPressed: priceFilter,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: Text(
                '${list.length} ürün',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: TextButton(
                        onPressed: () {
                          search.clear();
                          setState(() {
                            query = '';
                            category = 'Tümü';
                            onlyStock = false;
                            minPrice = maxPrice = null;
                            sort = 'Varsayılan';
                          });
                        },
                        child: const Text(
                          'Ürün bulunamadı · Filtreleri sıfırla',
                        ),
                      ),
                    )
                  : ProductGrid(list),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutCatalog extends StatelessWidget {
  const AboutCatalog({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('KRTS Group')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(
          leading: Icon(Icons.school_outlined),
          title: Text('Mini Katalog Uygulaması'),
          subtitle: Text(
            'Flutter eğitimi için hazırlanmış çevrimdışı katalog örneği.',
          ),
        ),
        ListTile(
          leading: Icon(Icons.inventory_2_outlined),
          title: Text('Ürünler ve görseller'),
          subtitle: Text(
            'WantAPI eğitim verileri kullanılır. Fiyatlar Türk lirası cinsinden eğitim amaçlı örnek tutarlardır. Markalar ilgili sahiplerine aittir.',
          ),
        ),
        ListTile(
          leading: Icon(Icons.shopping_bag_outlined),
          title: Text('Sepet simülasyonu'),
          subtitle: Text(
            'Demo siparişler geçmişe kaydedilir; ödeme veya gerçek sipariş gönderimi yapılmaz.',
          ),
        ),
        ListTile(
          leading: Icon(Icons.admin_panel_settings_outlined),
          title: Text('Yönetici paneli'),
          subtitle: Text(
            'Ürün, stok ve sipariş verileri cihazda saklanır. Yönetici girişi yalnızca eğitim amaçlı demo PIN korumasıdır.',
          ),
        ),
      ],
    ),
  );
}
