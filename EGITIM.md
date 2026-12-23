# Mini Katalog • Beş günlük uygulama rehberi

1. **Kurulum ve yapı.** example/hello_world.dart ile başlayın. Flutter çizim ve etkileşim için bir widget ağacı kurar. Dart, tür güvenliği ve Future ile asenkron veri yüklemeyi sağlar. lib/main.dart içinde MiniCatalog → BasketScope → MaterialApp → FutureBuilder → Home zincirini izleyin. Home bir StatelessWidget, aramayı saklayan Catalog bir StatefulWidget örneğidir.
2. **Dart ve arayüz.** List ürünleri, Set tekil kategorileri, Map özellik ve adetleri tutar. Null güvenliği için sepetin kayıt olmayan ürünleri nasıl ele aldığına bakın. Ana sayfada Text, Container, Row, Column, Padding, margin, Expanded ve Align örneklerini bulun. Kartları, düğmeleri ve bilgi ekranındaki ListTile öğelerini inceleyin.
3. **Navigasyon.** BuildContext widget'ın ağaçtaki konumunu gösterir. Hakkında ekranı Navigator.push ve MaterialPageRoute ile açılır. Adlandırılmış /catalog ve /product rotaları arguments ile ürün listesini veya seçilen ürünü alır. onGenerateRoute türleri denetler. Boş sepetten Navigator.pop ile geri dönün.
4. **JSON.** assets/data/products.json dosyasını lib/data/catalog.dart içinde rootBundle ve jsonDecode ile okuyun. Product.fromJson ve toJson dönüşümünü testte izleyin. Image.asset görselleri yükler. ListView.builder ana sayfada ve sepette kullanılır. Aramada eşleşmeyen bir ifade girip filtreleri sıfırlayın.
5. **Katalog.** Ana sayfadan kataloğa geçin. GridView kartlarında Telefon filtresini seçin. iPhone 15 Pro detayından ürünü sepete ekleyin. Miktarı ikiye yükselttiğinizde toplam 1998 dolar olmalıdır. Basket.change ile notifyListeners arasındaki ilişkiyi inceleyin. Sepeti boşaltın.

## Teslim kontrolü

Herkese açık GitHub deposunun kökünde README.md, pubspec.yaml, lib, assets, android, ios, test ve screenshots bulunmalıdır. GitHub adresinin ve görsellerin oturumsuz tarayıcıda açıldığını kontrol edin. Yönerge gereği herkese açık depo URL'si ve ekran görüntüleri birlikte teslim edilmelidir. Özel anahtar, local.properties, SDK veya derleme önbelleği yüklemeyin.

### Yönergeye göre proje kontrolü

| Gereksinim | Projedeki karşılığı |
|---|---|
| Flutter/Dart ve ek paketsiz uygulama | `pubspec.yaml`, Flutter SDK ve `material.dart` |
| Hello World, Stateless/Stateful widget | `example/hello_world.dart`, `Home`, `Catalog` |
| Temel widget ve liste örnekleri | `Home`, `AboutCatalog`, `Cart`, `ProductTile` |
| Navigator, MaterialPageRoute, Named Routes, Route Arguments | `lib/main.dart`, `lib/screens/catalog.dart` |
| JSON model ve fromJson/toJson | `lib/models/product.dart`, `lib/data/catalog.dart`, `assets/data/products.json` |
| Asset, arama, filtre, GridView | `lib/widgets/shared.dart`, `lib/screens/catalog.dart`, `assets/images/` |
| Ürün detayı ve sepet state simülasyonu | `lib/screens/detail.dart`, `lib/screens/cart.dart`, `lib/state/basket.dart` |
| README, hedef Flutter sürümü, çalıştırma adımları | `README.md` |
| Ekran görüntüleri | `screenshots/` altında 5 PNG |
| Herkese açık GitHub teslimi | [MrTopraKK/krts-mini-katalog](https://github.com/MrTopraKK/krts-mini-katalog) — kaynakların depoda bulunduğunu kontrol edin |

### Son kontrol adımları

1. `flutter --version` ile hedef sürümü kontrol edin (Flutter 3.50.3 / Dart 3.14.3).
2. `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test` ve `flutter build apk --debug` komutlarını başarıyla çalıştırın. `material.dart` yönerge gereği korunmuştur; yeni SDK'nın bu içe aktarım için verdiği bilgi düzeyindeki uyarılar dış paket eklemeyi gerektirmez.
3. Android cihazda ya da emülatörde `flutter run` ile ana ekran, arama, detay, sepete ekleme, adet değiştirme ve boşaltma akışlarını deneyin.
4. GitHub deposunun public olduğunu, README'nin ve 5 ekran görüntüsünün göründüğünü kontrol edin. Actions sekmesindeki doğrulama iş akışını inceleyin.
5. Yalnızca bu kontroller tamamlandığında GitHub URL'sini teslim edin.

