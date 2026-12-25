# iOS — Apple App Store Yükleme Kılavuzu

Apple App Store'a uygulama yüklemek için **macOS yüklü bir bilgisayar**, **Xcode (15 veya üzeri)** ve kurumun **Apple Developer Program** (kurumsal / resmi devlet hesabı) üyeliği gerekir.

---

## 1. Gereksinimler (macOS)
- **macOS** + **Xcode 15+** (App Store'dan güncel)
- **Flutter SDK** (3.x stable)
- **CocoaPods** (`brew install cocoapods` veya `sudo gem install cocoapods`)
- Kurumun **Apple Developer** ve **App Store Connect** yetkili hesabı

---

## 2. Projeyi Hazırlama (macOS Terminal)
Proje ana dizininde sırasıyla çalıştırın:

```bash
flutter clean
flutter pub get
cd ios
pod install --repo-update
cd ..
open ios/Runner.xcworkspace
```

> **Önemli:** Xcode'da `.xcodeproj` değil, her zaman **`ios/Runner.xcworkspace`** dosyasını açın.

---

## 3. Xcode İmzalama ve Kimlik Ayarları
1. Sol panelden **Runner** projesini → **TARGETS → Runner** → **Signing & Capabilities** sekmesini açın.
2. **Automatically manage signing** kutucuğunu işaretleyin.
3. **Team** alanından Emniyet Genel Müdürlüğü / kurumun Apple Developer hesabını seçin.
4. **Bundle Identifier** alanını App Store Connect'te oluşturacağınız benzersiz kimlikle eşleştirin:
   - Varsayılan: `tr.gov.egm.polis_radyosu`
   - *(Apple bazı durumlarda alt çizgi `_` yerine tire veya bitişik yazım önerebilir; gerekirse `tr.gov.egm.polisRadyosu` olarak güncelleyin.)*
5. **Background Modes** yeteneğinin altında **Audio, AirPlay, and Picture in Picture** seçeneğinin işaretli olduğunu doğrulayın (`ios/Runner/Info.plist` içinde `UIBackgroundModes -> audio` halihazırda eklenmiştir).
6. **General** sekmesinde:
   - **Display Name:** `Türkiye Polis Radyosu`
   - **Version:** `1.0.0` | **Build:** `1` (otomatik olarak `pubspec.yaml`'dan gelir)

---

## 4. Arşivleme ve App Store Connect'e Gönderme
1. Xcode üst çubuğundaki cihaz seçicisinden **Any iOS Device (arm64)** seçeneğini seçin.
2. Üst menüden **Product → Archive** komutunu çalıştırın.
3. Derleme bittiğinde açılan **Organizer** penceresinde ilgili arşivi seçip **Distribute App** butonuna tıklayın.
4. **App Store Connect → Upload** adımlarını izleyerek paketi Apple sunucularına gönderin.
5. `Info.plist` içinde `ITSAppUsesNonExemptEncryption = false` tanımlandığı için ek şifreleme ihracat beyanı beklemeden derleme işleme alınır.

---

## 5. App Store Connect Paneli Ayarları
1. **App Store Connect → Apps → (+) New App:**
   - Platform: **iOS**
   - Name: `Türkiye Polis Radyosu`
   - Primary Language: **Turkish**
   - Bundle ID: Xcode'da seçtiğiniz kimlik
   - SKU: `TR-EGM-POLIS-RADYOSU-01`
2. **App Information & Pricing:**
   - Kategori: **Music** (İkincil: **News**)
   - Fiyat: **Free (Ücretsiz)**
   - Yaş Derecelendirmesi (Age Rating): **4+**
   - Gizlilik Politikası URL'si: Kurum sitesindeki gizlilik politikası adresi
3. **App Privacy (Uygulama Gizliliği):**
   - **Data Not Collected (Veri Toplanmıyor)** seçeneğini işaretleyin (uygulama hiçbir kişisel veri toplamaz veya takip etmez).
4. **Görseller ve Metinler:**
   - Metinleri ve anahtar kelimeleri `teslim_paketi/MAGAZA_METINLERI_VE_GIZLILIK.md` dosyasından alın.
   - Uygulama ikonu `ios/Runner/Assets.xcassets/AppIcon.appiconset` içinde 19 boyutta hazırdır; ek olarak `teslim_paketi/magaza_gorselleri/app_store_icon_1024x1024.png` dosyası teslim edilmiştir.
   - Ekran görüntüleri: iPhone 6.7" / 6.9" (örn. iPhone 15/16 Pro Max simülatöründen) ve destekleniyorsa iPad 12.9" ekran görüntülerini yükleyin.
5. **App Review Information (İnceleme Notları):**
   - Giriş gerektirmez (**Sign-in required** kutucuğunu kapalı bırakın).
   - **Notes** alanına aşağıdaki İngilizce notu yapıştırmanız incelemeyi hızlandırır:
     > Official live radio mobile application of the Turkish National Police (Emniyet Genel Müdürlüğü - Türkiye Polis Radyosu). Plays public live streams over HTTPS (National & TSM channels), supports Apple CarPlay Audio (CPListTemplate + CPNowPlayingTemplate), shows FM frequencies across Türkiye, weekly broadcast schedule with optional local 30-minute program reminders, and allows users to save live stream audio recordings locally in the app's Files folder. No user account, login, tracking, or personal data collection is required.
6. **Build** bölümünden yüklediğiniz derlemeyi seçip **Add for Review → Submit to App Review** ile onaya gönderin.

---

## 6. Apple CarPlay Yetkilendirmesi (Önemli Adım)
Uygulamanın yerel Swift CarPlay arayüzü (`ios/Runner/CarPlaySceneDelegate.swift`, `CPTemplateApplicationSceneSessionRoleApplication`, Ulusal Yayın & TSM Yayını listesi ve `CPNowPlayingTemplate`) **tamamen hazır ve Xcode projesine bağlıdır**.

Apple güvenlik politikası gereği CarPlay'in araç ekranında görünmesi için kurumun Apple Developer hesabına **CarPlay Audio Entitlement** yetkisinin tanımlanması gerekir:
1. Kurumun Apple Developer hesabı yöneticisi https://developer.apple.com/contact/carplay/ adresinden **CarPlay Audio** yetkisi talep eder (resmi radyo uygulaması olduğu için genellikle birkaç iş günü içinde onaylanır).
2. Onay geldikten sonra Apple Developer portalında **Certificates, Identifiers & Profiles → Identifiers → Bundle ID** altında **Additional Capabilities → CarPlay Audio** kutucuğu işaretlenir.
3. `teslim_paketi/ios/Runner.entitlements.carplay` dosyasını `ios/Runner/Runner.entitlements` olarak kopyalayıp Xcode'da **Runner → Build Settings → Code Signing Entitlements** alanına `Runner/Runner.entitlements` yazın (veya **Signing & Capabilities** üzerinden ekleyin) ve yeniden **Archive** alın.
4. *(Onay beklenirken CarPlay Audio entitlement'ı olmadan da uygulama App Store'a sorunsuz yüklenebilir; Bluetooth/USB üzerinden araç ekranında "Şimdi Çalınıyor" kontrolleri hemen çalışır.)*

---

## 7. iOS İçin Halihazırda Yapılandırılmış Özellikler
- `CarPlaySceneDelegate.swift` + `Info.plist` CarPlay Sahnesi — Apple CarPlay araç ekranında Ulusal Yayın / TSM Yayını seçimi, direksiyon kontrolleri ve başsız (telefon cebinizdeyken) oynatma desteği.
- `UIBackgroundModes: audio` — Ekran kilitliyken ve arka planda kesintisiz canlı radyo yayını + Kilit Ekranı medya kontrolleri.
- `UIFileSharingEnabled` ve `LSSupportsOpeningDocumentsInPlace` — Alınan canlı yayın kayıtlarının iPhone **Dosyalar (Files)** uygulamasından da erişilebilmesi.
- `ITSAppUsesNonExemptEncryption: false` — Standart HTTPS dışında özel şifreleme kullanılmadığı beyanı.
- `LSApplicationQueriesSchemes` (`https`, `http`, `whatsapp`) — WhatsApp ve sosyal medya bağlantılarının sorunsuz açılması.
- iOS cihazlarda Android `Visualizer` yerine akıcı dahili spektrum animasyonu otomatik devreye girer; mikrofon izni istenmez.
