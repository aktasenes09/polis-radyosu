# Android — Google Play Store Yükleme Kılavuzu

Google Play Store yalnızca **kurumun kendi imzalama anahtarıyla (release keystore)** imzalanmış **`.aab` (Android App Bundle)** paketlerini kabul eder. (Test için üretilen `.apk` debug anahtarıyla imzalıdır.)

## 1. Kurumsal İmzalama Anahtarı (Keystore) Oluşturma (İlk Seferde Bir Kez)
```bash
keytool -genkey -v -keystore egm-polis-radyosu.jks -keyalg RSA -keysize 2048 -validity 10000 -alias polisradyosu
```
> **Önemli:** `.jks` dosyasını ve parolalarını kurum kasasında güvenle saklayın; sonraki güncellemeler aynı anahtarla imzalanmalıdır.

## 2. `android/key.properties` Dosyasını Oluşturma
`android/key.properties` dosyasını aşağıdaki şekilde ekleyin (Git'e göndermeyin):
```properties
storePassword=KURUM_KEYSTORE_PAROLASI
keyPassword=KURUM_KEY_PAROLASI
keyAlias=polisradyosu
storeFile=/tam/yol/egm-polis-radyosu.jks
```
Ardından `android/app/build.gradle.kts` içinde `signingConfigs` bloğunu `key.properties` okuyacak şekilde tanımlayıp `release` buildType'ına bağlayın.

## 3. Google Play Paketi (.aab) Üretme
Proje ana dizininde:
```bash
flutter pub get
flutter build appbundle --release
```
Üretilen dosya:
`build/app/outputs/bundle/release/app-release.aab`

## 4. Google Play Console Beyan Notları
- **Ön Plan Servisi (Foreground Service):** `mediaPlayback` — Canlı radyo yayınının ekran kapalıyken kesintisiz devam etmesi için.
- **Bildirim İzni (`POST_NOTIFICATIONS`):** Medya kontrolleri ve 30 dk öncesi program hatırlatıcıları için.
- **Ses İzni (`RECORD_AUDIO`):** Ortam/mikrofon kaydı yapılmaz; yalnızca Android `Visualizer` API'si ile çalan radyo sesinin canlı spektrum grafiğini çizmek için kullanılır. İzin verilmezse uygulama normal çalışmaya devam eder.
- **Hedef Yaş / İçerik:** Genel izleyici (EGM resmi radyo uygulaması).
