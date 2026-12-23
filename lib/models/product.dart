class Product {
  final int id, price;
  final int stock;
  final String name, description, image, tagline;
  final Map<String, String> specs;
  final String? selectedCategory;
  const Product(
    this.id,
    this.name,
    this.description,
    this.image,
    this.tagline,
    this.price,
    this.specs, {
    this.selectedCategory,
    this.stock = 10,
  });
  factory Product.fromJson(Map<String, dynamic> j) => Product(
    j['id'],
    j['name'],
    j['description'],
    j['image'],
    j['tagline'],
    int.parse(j['price'].toString().replaceAll(RegExp('[^0-9]'), '')) *
        (j['currency'] == 'USD' ? demoUsdTryRate : 1),
    Map<String, String>.from(j['specs']),
    selectedCategory: j['category'] as String?,
    stock: j['stock'] as int? ?? 10,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'image': image,
    'tagline': tagline,
    'price': price,
    'currency': 'TRY',
    'specs': specs,
    'stock': stock,
    if (selectedCategory != null) 'category': selectedCategory,
  };

  Product withStock(int amount) => Product(
    id,
    name,
    description,
    image,
    tagline,
    price,
    specs,
    selectedCategory: selectedCategory,
    stock: amount,
  );
  // WantAPI adresleri .png uzantılı olsa da ürün dosyaları JPEG biçimindedir.
  // Kaynak URL'yi değiştirmeden yerel dosyanın gerçek uzantısını kullanıyoruz.
  String get asset {
    if (image.isEmpty) return '';
    final filename = image.split('/').last;
    return 'assets/images/${filename.replaceFirst(RegExp(r'\.png$', caseSensitive: false), '.jpg')}';
  }

  String get category =>
      selectedCategory ??
      (name.startsWith('iPhone')
          ? 'Telefon'
          : name.contains('Mac')
          ? 'Bilgisayar'
          : name.startsWith('iPad')
          ? 'Tablet'
          : name.contains('Watch')
          ? 'Saat'
          : name.contains('Vision')
          ? 'Gözlük'
          : 'Ses');
}

// Sabit eğitim dönüşümü; canlı döviz kuru veya güncel satış fiyatı değildir.
const demoUsdTryRate = 45;

String trNumber(int value) {
  final digits = value.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${value < 0 ? '-' : ''}$grouped';
}

String tl(int value) => '${trNumber(value)} ₺';
