# KRTS Group | Mini Katalog ve Mağaza Uygulaması

Mobil Uygulama Geliştirme eğitimi kapsamında Flutter ve Dart kullanarak geliştirdiğim, teknoloji ürünlerinin incelenebildiği basit bir mobil katalog uygulamasıdır.

## Projenin amacı

Bu projede amacım, Flutter'ın temel yapı taşlarını küçük ama çalışan bir uygulama üzerinde bir araya getirmekti. Kullanıcının ana sayfadan ürün kataloğuna geçebildiği, istediği ürünü arayıp inceleyebildiği ve sepete ekleyebildiği anlaşılır bir alışveriş deneyimi tasarladım.

Uygulama gerçek bir e-ticaret sistemi değildir. Gerçek ödeme ve kullanıcı hesabı yerine mobil arayüz geliştirme, veri modelleme, sayfa geçişleri ve temel durum yönetimi konularına odaklandım.

## Uygulamada neler var?

- **Ana sayfa:** Tanıtım görseli, öne çıkan ürünler ve kataloğa hızlı geçiş.
- **Ürün kataloğu:** Telefon, bilgisayar, tablet, saat, gözlük ve ses olmak üzere 6 kategoride toplam 20 ürün.
- **Arama ve filtreleme:** Ürün adı, kategori, açıklama ve teknik özelliklerde arama; fiyat aralığı, stok filtresi, fiyat ve alfabetik sıralama.
- **Ürün detayları:** Ürün görseli, Türkçe açıklaması, teknik özellikleri ve Türk lirası (₺) cinsinden örnek fiyatı.
- **Sepet:** Ürün ekleme ve bildirim, adet artırma ve azaltma, ürün çıkarma, sepeti boşaltma ve toplam tutarı hesaplama.
- **Favoriler:** Ürün kartı ve detay ekranındaki kalp simgesi ile kişisel favori listesi oluşturulabilir.
- **Ürün karşılaştırma:** İki ürünün fiyatı, stoku ve teknik özellikleri yan yana incelenebilir.
- **Demo sipariş ve geçmiş:** Onaydan sonra stoklar azaltılır, sepet boşalır ve ürünlerin o andaki fiyatlarıyla sipariş geçmişi oluşturulur. Gerçek ödeme veya gönderim yapılmaz.
- **Yönetici paneli ve stok:** Ana sayfadan demo PIN ile girilen panelde ürün ekleme, düzenleme, silme ve stok miktarı değiştirme işlemleri yapılabilir. Stok sınırının üstünde sepete ekleme yapılmaz.
- **Yönetici istatistikleri:** Toplam ürün, stok, az stoklu ürünler, sipariş, satılan adet, demo sipariş tutarı ve kategori bazlı stok bilgileri gösterilir.
- **Alt navigasyon:** Ana sayfa, katalog, favoriler, siparişler ve sepet arasında hızlı geçiş.
- **Karanlık mod:** Ana sayfadaki tema düğmesiyle açık ve koyu tema arasında geçiş.
- **Kalıcı kayıt:** Ürün değişiklikleri, stoklar, sepet, favoriler, karşılaştırma seçimi, siparişler ve tema tercihi yerel cihazda kaydedilir.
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

İlk açılışta 20 ürün, her biri için 10 adet örnek stok ve boş sepet kullanılır. Sonraki açılışlarda yerel kayıt okunur. Android'de SharedPreferences, iOS'ta UserDefaults'a Flutter'ın yerleşik MethodChannel yapısıyla erişilir; dış paket veya sunucu bağlantısı yoktur. Bir demo siparişin stok güncellemesi, geçmiş kaydı ve sepet temizliği aynı JSON kaydının parçalarıdır. Bir ürün güncellendiğinde yeni fiyat ve stok sınırı sepete yansır. Ürün silinse dahi önceden tamamlanan siparişlerin bilgileri korunur.

**Demo yönetici girişi:** Ana sayfada Yönetici paneli düğmesine basıp `1234` PIN kodunu kullanabilirsiniz. Bu giriş eğitim amaçlıdır ve gerçek hesap güvenliği sağlamaz. Veriler cihaza özeldir; uygulama verileri silinirse kayıtlar da kaybolur. Android yerel depolaması emülatörde kapatıp açma testiyle doğrulanmıştır; iOS henüz test edilmemiştir.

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

### Güncel Türkçe ve TL sürümü

24 Aralık 2026 tarihinde Android emülatöründe alınan görüntüler:

| Ana sayfa | Türkçe ürün detayı | Sipariş geçmişi |
| --- | --- | --- |
| <img src="screenshots/06-tl-home.png" alt="Güncel ana sayfa" width="240"> | <img src="screenshots/07-tl-detail.png" alt="Türkçe ürün detayı" width="240"> | <img src="screenshots/08-tl-orders.png" alt="Demo sipariş geçmişi" width="240"> |

| Yönetici paneli | Yönetici istatistikleri |
| --- | --- |
| <img src="screenshots/09-tl-admin.png" alt="Ürün ve stok yönetimi" width="240"> | <img src="screenshots/10-tl-statistics.png" alt="Satış ve stok istatistikleri" width="240"> |

### İlk katalog sürümü (geliştirme arşivi)

Aşağıdaki ilk beş görüntü önceki USD sürümünü belgelemektedir.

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

İlk bağımlılık kurulumu ve Android derlemesi internet gerektirebilir. Üretilen Gradle wrapper JAR dosyası depoya eklenmez; Flutter SDK, Android derlemesi sırasında eksik wrapper dosyasını kendi önbelleğinden oluşturur. Android yapılandırmasında SDK Platform 36, Build Tools 36.0.0, NDK 28.2.13676358, Gradle 9.5.0 ve Android Gradle Plugin 9.3.1 kullanılır; Android Studio'nun JDK 25 ortamı tercih edilebilir.

iOS platform dosyaları projede bulunmaktadır, ancak iOS üzerinde çalışma ve derleme doğrulanmamıştır. iOS derlemesi için macOS ve Xcode gerekir.

## Proje klasör yapısı

```text
krts_mini_katalog/
├── lib/
│   ├── main.dart         # Uygulamanın giriş noktası ve sayfa rotaları
│   ├── data/             # JSON verisi ve yerel depolama bağlantısı
│   ├── models/           # Ürün ve demo sipariş modelleri
│   ├── screens/          # Katalog, sepet, yönetici ve ek ekranlar
│   ├── state/            # Katalog, stok, sipariş, tercih ve sepet durumu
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

Önceki USD sürümünde Android emülatöründe ana sayfa, katalog, Telefon kategorisi filtresi, ürün detayı ve sepet işlemleri denetlendi. Telefon filtresinde 5 ürün gösterildi. Örnek olarak 999 dolarlık iPhone 15 Pro sepete eklenip adedi ikiye çıkarıldığında toplamın 1998 dolar olduğu, azaltıldığında tekrar 999 dolara düştüğü görüldü. Sepet boşaltma işlemi de doğrulandı.

Yerel veri doğrulama betiği ile 20 ürünün JSON verileri, fiyatları, kategorileri ve görselleri kontrol edildi. Otomatik Flutter testleri ve kod analizi için aşağıdaki komutlar kullanılabilir:

```sh
dart tool/verify_catalog.dart
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
```

Mevcut test senaryoları ürün modeli, sepet hesaplamaları, arayüz akışları, yönetici PIN kontrolü, stok sınırları, sipariş onayı, favoriler, karşılaştırma, tema ve kayıtların yeniden yüklenmesini kapsar. Güncellenen kaynakların Dart analizinde hata veya uyarı bulunmamış, yalnızca `material.dart` için yönergeye bağlı bilgi iletileri görülmüştür. 20 ürünün, stok ve sipariş JSON verilerinin doğrulama betiği başarılıdır. GitHub Actions için analiz, test ve Android debug APK derlemesi içeren bir iş akışı hazırlanmıştır. [GitHub Actions doğrulaması](https://github.com/MrTopraKK/krts-mini-katalog/actions/runs/51456253142) başarıyla tamamlandı: bağımlılıklar, analiz, testler ve Android debug APK derlemesi geçti.

### 24 Aralık 2026 — Android doğrulaması (önceki USD sürümü)

VS Code terminalinden `flutter run -d emulator-5554 --no-pub` ile güncel APK derlenip Android Medium Phone API 37 emülatöründe çalıştırıldı. `flutter test --no-pub --reporter expanded` çalıştırıldığında sekiz testin tamamı başarılı oldu. İlk test çalıştırmasında yönetici düzenleme senaryosundaki geçici başarı bildirimi nedeniyle dokunma etkileşimi başarısız oldu; bildirim süresinin tamamlanması beklendikten sonra testlerin sekizi de geçti.

| İşlev | Emülatörde doğrulanan sonuç |
|---|---|
| Ana ekran ve alt gezinme | Başlangıçta 20 ürün ve 6 kategori gösterildi; beş sekme arasında geçiş yapıldı. |
| Arama, filtre, sıralama | Telefon filtresinde 5 ürün, 500 USD üst sınırında 1 ürün, eşleşmeyen aramada 0 ürün; sıfırlama ile 20 ürün. Fiyat artan/azalan ve ad A-Z sıralamaları çalıştı. |
| Ürün detayı, favoriler ve karşılaştırma | Detay bilgisi, favori ekleme/çıkarma, iki ürünün yan yana karşılaştırılması ve üçüncü seçim sınırı doğrulandı. |
| Sepet ve demo sipariş | 2 adet iPhone 15 Pro toplam 1998 USD; onaydan vazgeçince sepet korundu, onaylayınca boşaldı. Sipariş #1 geçmişte görüntülendi. |
| Stok yönetimi | iPhone stoku 10'dan 8'e, toplam stok 200'den 198'e düştü. Tek stoklu test ürününde ikinci adet engellendi; stok sıfırlanınca sepetten kaldırıldı ve stok filtresinde görünmedi. |
| Yönetici ve istatistik | Yanlış PIN reddedildi, doğru PIN ile giriş/çıkış çalıştı. Test ürünü eklendi, fiyatı 123'ten 150 USD'ye güncellendi, stoku düzenlendi ve ürün silindi. İstatistikte 1 sipariş, 2 satılan adet, 1998 USD ve 198 stok gösterildi. |
| Karanlık tema ve kalıcılık | Uygulama tamamen kapatılıp Android uygulama simgesinden yeniden açıldığında tema, sepet, favori, karşılaştırma seçimi, test ürünü, fiyat, stok ve sipariş geçmişi korundu. |
| Hakkında ekranı | Açıldı ve proje bilgileri gösterildi. |

Test sırasında oluşturulan geçici katalog ürünü silindi; emülatörde demo sipariş kaydı ve buna bağlı stok değişikliği bulunmaktadır. Yerel kayıtlar kaynak JSON kataloğunu değiştirmez. Android derlemesinde gelecek Flutter sürümlerine yönelik Kotlin Gradle eklentisi geçiş uyarısı görüldü; mevcut derleme başarıyla tamamlandı. iOS derlemesi, farklı ekran boyutları ve gerçek cihazlar henüz doğrulanmamıştır. Yeni platform kodları değiştiğinde hot reload yerine tam yeniden derleme gerekir.

### Türkçe katalog ve Türk lirası

20 ürünün açıklamaları, kısa tanıtım metinleri ve teknik özellikleri Türkçeleştirildi. Marka ve model adları korundu. Fiyatlar eğitim amaçlı sabit 1 USD = 45 TL örnek dönüşümüyle yerel JSON dosyasına yazıldı. Canlı kur kullanılmaz; bunlar gerçek satış fiyatları değildir. Fiyat gösterimi, arama ve filtreleme, karşılaştırma, sepet, yönetici fiyat girişleri, istatistikler ve sipariş geçmişi TL cinsindendir. Eski yerel kayıt (sürüm 1) bir kez TL'ye dönüştürülür; kaydedilmiş stok, sipariş, sepet ve tercihler korunur. Kullanıcının kendi düzenlediği ürün metinleri otomatik olarak değiştirilmez. İlk beş ekran görüntüsü önceki USD sürümüne, diğer beş görüntü güncel TL sürümüne aittir. Güncelleme sonrasında dokuz otomatik testin tamamı geçti. Android emülatöründe yeni APK açıldı; 20 ürün, iPhone 15 Pro için 44.955 TL, Türkçe açıklama ve özellikler, 8 adet kalan stok, kayıtlı favori ve karşılaştırma seçimi doğrulandı. Önceden oluşturulan 2 adetlik demo sipariş geçmişte 89.910 TL olarak görüntülendi.

## Sonuç

Bu projede basit bir katalog fikrini, verileri yerel olarak okuyabilen ve kullanıcı etkileşimlerine karşılık verebilen bir mobil uygulama haline getirmeyi hedefledim. Arayüz, veri modeli ve uygulama mantığını ayrı bölümlere ayırmanın projeyi daha anlaşılır ve geliştirilebilir kıldığını bu çalışma gösteriyor.

Mini Katalog; Flutter'ın temel bileşenlerini, gezinme mantığını, JSON veri yapısını ve durum yönetimini tek bir örnek üzerinde birleştiren eğitim projesidir. Eklenen mağaza işlevleriyle ürün yönetimi, yerel stok ve sipariş süreçleri de simüle edilir. Gerçek kullanıcı hesapları, sunucu, ödeme ve çok cihazlı senkronizasyon kapsam dışındadır.

## Kaynaklar

- [Mobil Uygulama Geliştirme – Android / iOS Proje Yönergesi](https://docs.google.com/document/d/1niJigYmgw7D3blKO4gYCrTxgmfCGcLLJ5r1SehSn_g4/edit)
- [WantAPI – Ürün verileri](https://wantapi.com/products.php)
- [WantAPI – Banner görseli](https://wantapi.com/assets/banner.png)
- [Eğitim adımları ve teslim kontrolü](EGITIM.md)

Ürün bilgileri, görselleri ve fiyatları eğitim ve demonstrasyon amaçlıdır. Markalar ve ürün görselleri ilgili hak sahiplerine aittir. Gerçek ödeme veya sipariş işlemi yapılmaz.

**Mustafa Toprak Karataş**

