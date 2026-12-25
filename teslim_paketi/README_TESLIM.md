# Türkiye Polis Radyosu — Kurumsal Mağaza Son Teslim Paketi (Android & iOS)

Bu paket, **Türkiye Polis Radyosu** mobil uygulamasının **Emniyet Genel Müdürlüğü — Bilgi İşlem ve Haberleşme Daire Başkanlığı** tarafından **Google Play Store** ve **Apple App Store** hesaplarına kurum adına yüklenmesi için hazırlanmıştır.

Uygulama **Flutter (tek kaynak kod)** ile Android ve iOS için birlikte geliştirilmiştir.

---

## 1. Teslim Paketi İçeriği

```text
polis_radyosu/
├── lib/                                       # Uygulama kaynak kodları (Dart/Flutter)
├── assets/                                    # Şeffaf logo, uygulama ikonu, Türkiye haritası, 192 il/ilçe frekans CSV
├── android/                                   # Android projesi (Gradle, Kotlin MainActivity, Manifest, FileProvider)
├── ios/                                       # iOS Xcode projesi (Info.plist, 19 adet AppIcon)
├── pubspec.yaml & pubspec.lock                # Bağımlılıklar ve sürüm numarası (1.0.0+1)
└── teslim_paketi/
    ├── README_TESLIM.md                       # Bu genel teslim belgesi
    ├── MAGAZA_METINLERI_VE_GIZLILIK.md        # Google Play & App Store açıklamaları, veri güvenliği ve gizlilik metni
    ├── magaza_gorselleri/
    │   ├── google_play_icon_512x512.png       # Google Play yüksek çözünürlüklü uygulama ikonu (512x512 RGB)
    │   ├── google_play_feature_graphic_1024x500.png  # Google Play öne çıkan görsel (1024x500 RGB)
    │   └── app_store_icon_1024x1024.png       # App Store uygulama ikonu (1024x1024 RGB, alfa kanalsız)
    ├── android/
    │   ├── GOOGLE_PLAY_YUKLEME_KILAVUZU.md    # Adım adım kurumsal imzalama ve Google Play yükleme talimatı
    │   ├── key.properties.example             # İmzalama yapılandırma şablonu
    │   ├── app-release.apk                    # (GitHub Actions ZIP içinde) Doğrudan test amaçlı APK
    │   └── app-release.aab                    # (GitHub Actions ZIP içinde) Önizleme AAB (mağaza için kurum anahtarıyla yeniden derlenir)
    └── ios/
        ├── APP_STORE_YUKLEME_KILAVUZU.md      # Adım adım macOS / Xcode, CarPlay ve App Store Connect yükleme talimatı
        └── Runner.entitlements.carplay        # Apple CarPlay Audio yetkisi onaylandığında kullanılacak entitlements şablonu
```

---

## 2. Temel Teknik Bilgiler

| Alan | Değer |
| :--- | :--- |
| **Uygulama Adı** | Türkiye Polis Radyosu |
| **Slogan** | Huzurun ve Güvenin Sesi |
| **Sürüm (`pubspec.yaml`)** | `1.2.0+3` (Sürüm Adı: `1.2.0`, Derleme Kodu: `3`) |
| **Android Paket Adı (`applicationId`)** | `tr.gov.egm.polis_radyosu` |
| **iOS Bundle Identifier** | `tr.gov.egm.polis_radyosu` *(Kurum Apple hesabında gerekirse `tr.gov.egm.polisRadyosu` olarak değiştirilebilir)* |
| **Araç İçi Destek** | Android Auto (Medya Tarama + Direksiyon/Sesli Kontrol) ve Apple CarPlay (İstasyon Listesi + Şimdi Çalınıyor) |
| **Ulusal Yayın Akışı** | `https://m.egm.gov.tr:8093/;` |
| **TSM Yayın Akışı** | `https://m.egm.gov.tr:8095/;` (`TSM / 94.4 Ankara Radyosu`) |
| **Frekans Kaynağı** | `https://www.polisradyosu.pol.tr/frekanslar` (192 il/ilçe dahili veri) |
| **İletişim / Sosyal Medya** | WhatsApp `+905521550006`, Instagram / Facebook / X / NSosyal `@polisradyosutr`, YouTube `@TurkiyePolisRadyosu` |
| **Geliştirme Altyapısı** | Flutter 3.x (Stable), Java 17 (Android), Xcode 15+ (iOS) |

---

## 3. Hızlı Başlangıç (Bilgi İşlem Ekibi İçin)

1. **Android (Google Play Store):**
   - `teslim_paketi/android/GOOGLE_PLAY_YUKLEME_KILAVUZU.md` dosyasını izleyin.
   - `android/app/build.gradle.kts` dosyası `android/key.properties` dosyasını **otomatik olarak okuyacak** şekilde yapılandırılmıştır; Gradle dosyasında manuel düzenleme gerekmez.
   - Kurumsal `.jks` anahtarınızla `flutter build appbundle --release` komutunu çalıştırıp oluşan `.aab` dosyasını Google Play Console'a yükleyin.

2. **iOS (Apple App Store):**
   - `teslim_paketi/ios/APP_STORE_YUKLEME_KILAVUZU.md` dosyasını izleyin.
   - macOS üzerinde `flutter pub get && cd ios && pod install` sonrasında `ios/Runner.xcworkspace` dosyasını Xcode ile açıp kurum **Team** ve **Bundle ID** bilgisini seçerek **Product → Archive → Distribute App** adımıyla App Store Connect'e gönderin.

3. **Mağaza Listeleme Metinleri, Görseller ve Gizlilik:**
   - Her iki mağaza için hazır açıklamalar, anahtar kelimeler, Veri Güvenliği / App Privacy yanıtları ve Gizlilik Politikası taslağı `teslim_paketi/MAGAZA_METINLERI_VE_GIZLILIK.md` dosyasındadır.
   - Zorunlu ikonlar ve Google Play öne çıkan görseli `teslim_paketi/magaza_gorselleri/` klasöründedir.
