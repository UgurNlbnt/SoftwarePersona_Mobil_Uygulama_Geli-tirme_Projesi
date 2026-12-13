<div align="center">

# Mini Katalog

**Flutter ile geliştirdiğim, çevrimdışı da çalışan bir ürün kataloğu**

![Flutter](https://img.shields.io/badge/Flutter-3.32.2-1661B7?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.8.1-075985?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Android_%C2%B7_iOS-131D32)
![Test](https://img.shields.io/badge/Flutter_test-7_senaryo-087A60)

[Çalıştırma](#çalıştırma) · [Veri kaynakları](#veri-kaynakları) · [Testler](#testler) · [Ekran görüntüleri](screenshots/)

</div>

Bu projede bir ürünü bulup sepete ekleme sürecini olabildiğince kısa tuttum. Ana sayfadaki **+** düğmesiyle ürünü doğrudan sepete ekleyebilirsin. Özelliklerine bakmak veya birden fazla almak istersen ürünün fotoğrafına dokunman yeterli.

| Ana sayfa | Ürün listesi | Ürün detayı |
| :---: | :---: | :---: |
| [![Kategoriler ve öne çıkan ürünler](screenshots/01-ana-sayfa.png)](screenshots/01-ana-sayfa.png) | [![Arama ve kategori filtreli liste](screenshots/02-urun-listesi.png)](screenshots/02-urun-listesi.png) | [![AirPods Max özellikleri ve adet seçimi](screenshots/03-urun-detayi.png)](screenshots/03-urun-detayi.png) |

<details>
<summary><strong>Sepet ekranını göster</strong></summary>

<p align="center"><img src="screenshots/04-sepet.png" width="280" alt="Sepetteki ürün ve toplam tutar"></p>

Aynı ürünü tekrar eklediğinde yeni satır açılmıyor, adedi artıyor. Son adedi çıkarınca ürün sepetten siliniyor. Sipariş onayı bir simülasyon. Ödeme alınmıyor ve sunucuya sipariş gönderilmiyor. Uygulama kapanınca sepet sıfırlanıyor.

</details>

## Çalıştırma

Projeyi **Flutter 3.32.2 stable** ve **Dart 3.8.1** ile geliştirdim. Flutter SDK ve Git kurulu olmalı. Android için Android Studio üzerinden bir emülatör başlatabilir veya USB hata ayıklaması açık bir telefon bağlayabilirsin. iOS için macOS, Xcode ve bir simülatör ya da uygun şekilde yapılandırılmış bir cihaz gerekiyor.

```bash
git clone https://github.com/UgurNlbnt/SoftwarePersona_Mobil_Uygulama_Geli-tirme_Projesi.git
cd SoftwarePersona_Mobil_Uygulama_Geli-tirme_Projesi
flutter doctor
flutter pub get
flutter devices
flutter run
```

Birden fazla cihaz bağlıysa `flutter devices` çıktısındaki kimlikle `flutter run -d <cihaz-kimliği>` komutunu kullanabilirsin. VS Code'da çalıştırmak için `pubspec.yaml` dosyasının bulunduğu klasörü açıp Flutter eklentisiyle cihazı seç ve **F5** tuşuna bas.

## Uygulamayı dene

1. Ana sayfada **Ses** kategorisini aç. Dört ürün listelenir.
2. Arama alanına **AirPods** yaz. İki ürün kalır.
3. **AirPods Max** kartına dokun. Adedi ikiye çıkarıp **Sepete ekle** ve ardından **Sepete git** düğmesine bas.
4. Toplam tutar **1.098 dolar** olur. Bir adet çıkarınca tutar **549 dolara** iner.
5. **Siparişi tamamla** ekranında **Vazgeç** dersen sepet korunur. **Onayla** dersen boş sepet ekranı açılır.

## Veri kaynakları

İlk açılışta [yerel JSON dosyasındaki](assets/products.json) 20 ürün ve [pakete eklediğim görseller](assets/images/) kullanılıyor. Böylece uygulamayı internet bağlantısı olmadan da deneyebilirsin. Ana sayfada sepetin solundaki ayarlar simgesinden canlı kaynaklara geçebilirsin.

| Kaynak | Nasıl kullanılıyor? |
| --- | --- |
| Yerel katalog | WantAPI verilerinden hazırladığım Türkçe açıklamalar, altı kategori ve WebP görseller |
| [WantAPI](https://wantapi.com/products.php) | `data` listesindeki ürünler, özellikler ve [banner](https://wantapi.com/assets/banner.png) |
| [Fake Store API](https://fakestoreapi.com/products) | Doğrudan dizi olarak gelen ürünler |
| [DummyJSON](https://dummyjson.com/products) | `products` listesindeki ürünler ve `thumbnail` görselleri |

Canlı servislerin metinleri kendi dillerinde gösteriliyor. İstek 10 saniyede tamamlanmazsa veya veri okunamazsa mevcut liste korunuyor. **Tekrar dene** düğmesiyle yeniden istek gönderebilirsin.

Fiyatlar ABD doları cinsinden. Örneğin WantAPI'den gelen `$2,499` değerini okurken binlik ayırıcıyı kaldırıyorum. Sepet hesabını sent üzerinden yapıyorum.

## Kod yapısı

| Dosya | Görevi |
| --- | --- |
| [main.dart](lib/main.dart) | Material teması, uygulama boyunca paylaşılan sepet ve isimlendirilmiş rotalar |
| [product.dart](lib/models/product.dart) · [cart.dart](lib/models/cart.dart) | JSON dönüşümleri, adet ve tutar hesapları |
| [catalog.dart](lib/services/catalog.dart) | Yerel JSON okuma ve Dart'ın `HttpClient` sınıfıyla canlı veri alma |
| [home.dart](lib/screens/home.dart) · [products.dart](lib/screens/products.dart) | Kaynak seçimi, arama, kategori filtresi ve `GridView.builder` |
| [detail.dart](lib/screens/detail.dart) · [basket.dart](lib/screens/basket.dart) | Rota ile gelen ürün, adet seçimi ve `ListView.builder` ile sepet |
| [shared.dart](lib/widgets/shared.dart) | Ortak kartlar, görseller, adet düğmeleri ve sepet rozeti |

Ekran geçişlerinde `Navigator.pushNamed` ile seçilen ürünü veya filtreyi diğer sayfaya aktarıyorum. Arama ve adet seçimi için `setState`, ortak sepet için `ChangeNotifier` ve `ListenableBuilder` kullandım. Uygulamaya üçüncü taraf Flutter paketi eklemedim.

## Testler

```bash
flutter analyze
flutter test
```

- [Model testleri](test/catalog_test.dart) üç farklı JSON yapısını, hatalı veriyi, fiyat dönüşümünü ve aynı numaralı ürünlerin farklı servislerde karışmamasını kontrol ediyor.
- [Arayüz testleri](test/widget_test.dart) yerel görselleri, kategoriyle birlikte aramayı, boş sonucu, detaydan ve karttan eklemeyi, adet değişimini ve sipariş onayını kontrol ediyor.

Testler canlı servislere bağlanmadan çalışıyor. Ekran görüntülerini Flutter'ın test ortamında 412 × 892 mantıksal piksel boyutunda, iki kat çözünürlükte aldım.

---

**Uğur Nalbant** · [GitHub](https://github.com/UgurNlbnt) · Software Persona Mobil Uygulama Geliştirme Projesi

Ürün verileri ve görselleri eğitim amacıyla [WantAPI](https://wantapi.com/) üzerinden alınmıştır. Ürün adları ve markalar ilgili sahiplerine aittir. Yazı tipi [Rubik · SIL Open Font License](assets/fonts/OFL.txt).
