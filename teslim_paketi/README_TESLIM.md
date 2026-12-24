# Türkiye Polis Radyosu — Mağaza Teslim Paketi

Bu proje **Flutter (tek kaynak kod)** ile Android ve iOS için birlikte geliştirilmiştir.
Bilgi İşlem ve Haberleşme Daire Başkanlığı'nın uygulamayı **Google Play Store** ve **Apple App Store** hesaplarına kurum adına yükleyebilmesi için tüm proje deposunun tamamı (`polis-radyosu`) ile birlikte aşağıdaki platform bazlı klasörler ve kılavuzlar hazırlanmıştır.

## Teslim Edilecekler

1. **Kaynak Kodun Tamamı (GitHub Deposu veya ZIP):**
   - `lib/` (uygulama kodları, yayın akışı, trafik kuralları, hatırlatıcı ve kaydedici)
   - `assets/` (şeffaf logo, uygulama ikonu, Türkiye frekans haritası, 192 il/ilçe frekans listesi)
   - `android/` (Android projesi, Manifest, Kotlin `MainActivity`, Gradle yapılandırması)
   - `ios/` (iOS Xcode projesi, `Info.plist`, 19 adet AppIcon görseli)
   - `pubspec.yaml` ve `pubspec.lock`

2. **Platform Klasörleri:**
   - `teslim_paketi/android/` → Google Play yükleme ve kurumsal imzalama kılavuzu + yerel test `.apk` / `.aab` çıktıları
   - `teslim_paketi/ios/` → App Store Connect / Xcode yükleme kılavuzu

## Temel Teknik Bilgiler
- **Uygulama Adı:** Türkiye Polis Radyosu
- **Paket / Bundle ID:** `tr.gov.egm.polis_radyosu` (iOS'ta kurum profiline göre `tr.gov.egm.polisRadyosu` olarak güncellenebilir)
- **Ulusal Yayın Akışı:** `https://m.egm.gov.tr:8093/;`
- **TSM Yayın Akışı:** `https://m.egm.gov.tr:8095/;`
- **Flutter Sürümü:** 3.x (stable)
