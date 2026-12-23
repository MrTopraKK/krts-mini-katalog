# KRTS Group | Mini Katalog Uygulaması

Mobil Uygulama Geliştirme eğitimi kapsamında Flutter ve Dart kullanarak geliştirdiğim, teknoloji ürünlerinin incelenebildiği basit bir mobil katalog uygulamasıdır.

## Projenin amacı

Bu projede amacım, Flutter'ın temel yapı taşlarını küçük ama çalışan bir uygulama üzerinde bir araya getirmekti. Kullanıcının ana sayfadan ürün kataloğuna geçebildiği, istediği ürünü arayıp inceleyebildiği ve sepete ekleyebildiği anlaşılır bir alışveriş deneyimi tasarladım.

Uygulama gerçek bir e-ticaret sistemi değildir. Ödeme, sipariş ve kullanıcı hesabı gibi işlemler yerine mobil arayüz geliştirme, veri modelleme, sayfa geçişleri ve temel durum yönetimi konularına odaklandım.

## Uygulamada neler var?

- **Ana sayfa:** Tanıtım görseli, öne çıkan ürünler ve kataloğa hızlı geçiş.
- **Ürün kataloğu:** Telefon, bilgisayar, tablet, saat, gözlük ve ses olmak üzere 6 kategoride toplam 20 ürün.
- **Arama ve filtreleme:** Ürün adına veya kategoriye göre arama ve sonuçların anlık güncellenmesi.
- **Ürün detayları:** Ürün görseli, açıklaması, öne çıkan özellikleri ve örnek fiyatı.
- **Sepet:** Ürün ekleme, adet artırma ve azaltma, ürün çıkarma, sepeti boşaltma ve toplam tutarı hesaplama.
- **Çevrimdışı kullanım:** Ürün verileri ve görseller uygulamayla birlikte yerel olarak sunulur.

## Geliştirme süreci

Projeyi hazırlarken eğitim yönergesindeki beş günlük öğrenme planını temel aldım.

| Aşama | Projede yapılan çalışma |
| --- | --- |
| 1. Flutter'a giriş | Proje yapısı oluşturuldu. Ayrı bir Hello World örneği hazırlandı. StatelessWidget ve StatefulWidget kullanıldı. |
| 2. Dart ve arayüz | List, Set ve Map koleksiyonları ile temel widget'lar kullanıldı. Kartlar, butonlar ve renk teması oluşturuldu. |
| 3. Navigasyon | Navigator, MaterialPageRoute, Named Routes ve Route Arguments ile ekranlar arası geçiş ve veri aktarımı sağlandı. |
| 4. JSON ve listeleme | Product modeli, fromJson/toJson metotları, yerel JSON verileri, Image.asset ve ListView.builder kullanıldı. |
| 5. Mini katalog | GridView ile katalog ekranı, ürün detayları, arama, filtreleme ve sepet simülasyonu bir araya getirildi. |

### Veri ve durum yönetimi

Ürünleri doğrudan arayüz koduna yazmak yerine `assets/data/products.json` dosyasında tuttum. JSON verileri okunarak `Product` modeline dönüştürülüyor ve ekranlarda aynı model kullanılıyor. Böylece ürün verisi ile arayüz birbirinden ayrı kalıyor.

Katalogda arama ve seçili kategori bilgileri `StatefulWidget` ve `setState()` ile yönetiliyor. Sepet için `ChangeNotifier` ve `InheritedNotifier` kullanıldı. Ürün adetleri değiştiğinde sepet toplamı ve uygulamadaki sepet göstergesi de güncelleniyor.

Sepet yalnızca uygulama belleğinde tutulur; uygulama yeniden başlatıldığında sıfırlanır.

## Kullanılan teknolojiler

| Teknoloji / araç | Kullanım amacı |
| --- | --- |
| Flutter SDK | Mobil arayüz ve uygulama geliştirme |
| Dart | Uygulama mantığı ve veri modelleri |
| Material (`material.dart`) | Flutter'ın yerleşik arayüz bileşenleri |
| Visual Studio Code | Kod geliştirme |
| Android Studio ve Android Emulator | Android ortamı ve uygulamanın çalıştırılması |
| JSON | Yerel ürün verilerinin saklanması |

**Geliştirme ortamında kontrol edilen sürümler:** Flutter 3.50.4 ve Dart 3.14.4. Projenin tanımlı asgari sürümleri Flutter 3.50.3 ve Dart 3.14.3'tür; GitHub Actions yapılandırması hedef olarak Flutter 3.50.3 kullanır.

Eğitim yönergesine uygun olarak üçüncü taraf Flutter paketi kullanılmamıştır. Testler için Flutter SDK içinde gelen `flutter_test` kullanılır.

## Ekran görüntüleri

| Ana sayfa | Ürün kataloğu | Ürün detayı |
| --- | --- | --- |
| <img src="screenshots/01-home.png" alt="Ana sayfa" width="240"> | <img src="screenshots/02-catalog.png" alt="Ürün kataloğu" width="240"> | <img src="screenshots/03-detail.png" alt="Ürün detayı" width="240"> |

| Sepet | Boş sepet |
| --- | --- |
| <img src="screenshots/04-cart.png" alt="Sepet" width="240"> | <img src="screenshots/05-empty.png" alt="Boş sepet" width="240"> |

## Projeyi çalıştırma

Bilgisayarınızda Flutter SDK, Git, Visual Studio Code ve Android Studio kurulu olmalıdır. VS Code için Flutter ve Dart eklentilerini yükleyin. Android Studio Device Manager üzerinden bir Android emülatörü başlatın veya USB hata ayıklaması açık bir Android cihaz bağlayın.

1. Projeyi GitHub'dan klonlayın veya ZIP olarak indirip bir klasöre çıkarın.

   ```sh
   git clone https://github.com/MrTopraKK/krts-mini-katalog.git
   cd krts-mini-katalog
   ```

2. Proje klasörünü VS Code'da açın. `pubspec.yaml` dosyasının bulunduğu klasörde şu komutları çalıştırın:

   ```sh
   flutter doctor -v
   flutter pub get
   flutter devices
   flutter run
   ```

   Alternatif olarak VS Code'da Android cihazını seçip **F5** ile **KRTS Group • Mini Katalog** çalıştırma profilini başlatabilirsiniz.

İlk bağımlılık kurulumu ve Android derlemesi internet gerektirebilir. Android yapılandırmasında SDK Platform 36, Build Tools 36.0.0, NDK 28.2.13676358, Gradle 9.5.0 ve Android Gradle Plugin 9.3.1 kullanılır; Android Studio'nun JDK 25 ortamı tercih edilebilir.

iOS platform dosyaları projede bulunmaktadır, ancak iOS üzerinde çalışma ve derleme doğrulanmamıştır. iOS derlemesi için macOS ve Xcode gerekir.

## Proje klasör yapısı

```text
krts_mini_katalog/
├── lib/
│   ├── main.dart         # Uygulamanın giriş noktası ve sayfa rotaları
│   ├── data/             # JSON verisini okuma
│   ├── models/           # Product veri modeli
│   ├── screens/          # Ana sayfa, katalog, detay ve sepet
│   ├── state/            # Sepet durumu ve hesaplamalar
│   └── widgets/          # Ortak arayüz bileşenleri
├── assets/
│   ├── data/             # Ürün JSON dosyası
│   └── images/           # Banner ve ürün görselleri
├── example/              # Hello World örneği
├── test/                 # Otomatik testler
├── screenshots/          # Uygulama ekran görüntüleri
├── android/              # Android platform dosyaları
├── ios/                  # iOS platform dosyaları
├── pubspec.yaml          # Proje ve asset tanımları
└── README.md             # Proje raporu
```

## Test ve doğrulama

Android emülatöründe ana sayfa, katalog, Telefon kategorisi filtresi, ürün detayı ve sepet işlemleri denetlendi. Telefon filtresinde 5 ürün gösterildi. Örnek olarak 999 dolarlık iPhone 15 Pro sepete eklenip adedi ikiye çıkarıldığında toplamın 1998 dolar olduğu, azaltıldığında tekrar 999 dolara düştüğü görüldü. Sepet boşaltma işlemi de doğrulandı.

Yerel veri doğrulama betiği ile 20 ürünün JSON verileri, fiyatları, kategorileri ve görselleri kontrol edildi. Otomatik Flutter testleri ve kod analizi için aşağıdaki komutlar kullanılabilir:

```sh
dart tool/verify_catalog.dart
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
```

Mevcut testler ürün modeli ve sepet hesaplamalarının yanı sıra arayüz akışlarını kapsar. GitHub Actions için analiz, test ve Android debug APK derlemesi içeren bir iş akışı hazırlanmıştır. Son otomatik test çalıştırması bu geliştirme oturumunda tamamlanmadığı için doğrulama sonucu ayrıca kontrol edilmelidir.

## Sonuç

Bu projede basit bir katalog fikrini, verileri yerel olarak okuyabilen ve kullanıcı etkileşimlerine karşılık verebilen bir mobil uygulama haline getirmeyi hedefledim. Arayüz, veri modeli ve uygulama mantığını ayrı bölümlere ayırmanın projeyi daha anlaşılır ve geliştirilebilir kıldığını bu çalışma gösteriyor.

Mini Katalog; Flutter'ın temel bileşenlerini, gezinme mantığını, JSON veri yapısını ve durum yönetimini tek bir örnek üzerinde birleştiren eğitim projesidir. Proje ileride gerçek bir servisle veri alışverişi veya kalıcı sepet kaydı gibi özelliklerle genişletilebilir, ancak bu konular mevcut eğitim kapsamı dışında bırakılmıştır.

## Kaynaklar

- [Mobil Uygulama Geliştirme – Android / iOS Proje Yönergesi](https://docs.google.com/document/d/1niJigYmgw7D3blKO4gYCrTxgmfCGcLLJ5r1SehSn_g4/edit)
- [WantAPI – Ürün verileri](https://wantapi.com/products.php)
- [WantAPI – Banner görseli](https://wantapi.com/assets/banner.png)
- [Eğitim adımları ve teslim kontrolü](EGITIM.md)

Ürün bilgileri, görselleri ve fiyatları eğitim ve demonstrasyon amaçlıdır. Markalar ve ürün görselleri ilgili hak sahiplerine aittir. Gerçek ödeme veya sipariş işlemi yapılmaz.

**Mustafa Toprak Karataş**
