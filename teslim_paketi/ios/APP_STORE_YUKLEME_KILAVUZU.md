# iOS — Apple App Store Yükleme Kılavuzu

iOS paketinin App Store'a yüklenmesi için **macOS yüklü bir bilgisayar**, **Xcode** ve kurumun **Apple Developer Program** hesabı gerekir.

## 1. Hazırlık (macOS üzerinde)
Proje ana dizininde:
```bash
flutter pub get
cd ios && pod install && cd ..
open ios/Runner.xcworkspace
```

## 2. Xcode İmzalama Ayarları
1. Sol panelden **Runner** projesini seçin → **Signing & Capabilities** sekmesine girin.
2. **Team** alanından kurumun Apple Developer hesabını seçin.
3. **Bundle Identifier** alanını kurum hesabındaki kayıtlı kimlikle eşleştirin (örn. `tr.gov.egm.polisRadyosu`).
4. **Background Modes** altında **Audio, AirPlay, and Picture in Picture** işaretli olduğunu doğrulayın (`Info.plist` içinde `audio` zaten tanımlıdır).

## 3. Arşivleme ve App Store Connect'e Yükleme
1. Üst cihaz seçicisinden **Any iOS Device (arm64)** seçin.
2. Menüden **Product → Archive** komutunu çalıştırın.
3. Açılan Organizer penceresinde **Distribute App → App Store Connect → Upload** adımlarını izleyin.
4. App Store Connect panelinde sürüm bilgilerini, ekran görüntülerini ve gizlilik politikası bağlantısını (`https://www.polisradyosu.pol.tr`) ekleyip incelemeye gönderin.

## 4. Notlar
- `ios/Runner/Assets.xcassets/AppIcon.appiconset` içinde 19 adet Türkiye Polis Radyosu uygulama ikonu hazırdır.
- `Info.plist` içinde arka planda ses çalma (`UIBackgroundModes: audio`) ve Dosyalar uygulamasında kayıtların görünmesi (`UIFileSharingEnabled`) yapılandırılmıştır.
