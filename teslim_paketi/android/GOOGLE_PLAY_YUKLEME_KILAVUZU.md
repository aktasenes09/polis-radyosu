# Android — Google Play Store Yükleme Kılavuzu

Google Play Store yalnızca **kurumun kendi imzalama anahtarıyla (release keystore)** imzalanmış **`.aab` (Android App Bundle)** paketlerini kabul eder.  
Test amacıyla üretilen `.apk` ve önizleme `.aab` dosyaları debug anahtarıyla imzalıdır; mağazaya yüklemeden önce aşağıdaki adımlarla **kurumsal anahtar ile** imzalanmış `.aab` üretilmelidir.

---

## 1. Gereksinimler
- **Flutter SDK** (3.x stable — `flutter --version` ile doğrulayın)
- **JDK 17** (`java -version` ile doğrulayın)
- **Android SDK** (Android Studio veya Android Command-line Tools)
- Kurumun **Google Play Console** geliştirici hesabı

---

## 2. Kurumsal İmzalama Anahtarı (Keystore) Oluşturma
*(Kurumun mevcut bir yükleme anahtarı yoksa ilk seferde bir kez çalıştırılır)*

```bash
keytool -genkey -v \
  -keystore egm-polis-radyosu.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias polisradyosu
```

> **KRİTİK GÜVENLİK UYARISI:**  
> `egm-polis-radyosu.jks` dosyasını ve parolalarını kurum kasasında güvenle saklayın. Bu dosyayı **asla** Git deposuna eklemeyin. Sonraki tüm uygulama güncellemeleri bu anahtarla (veya Play App Signing üzerinden) imzalanacaktır.

---

## 3. `android/key.properties` Dosyasını Oluşturma
`teslim_paketi/android/key.properties.example` dosyasını `android/key.properties` olarak kopyalayıp kendi bilgilerinizle doldurun:

```properties
storePassword=KURUM_KEYSTORE_PAROLASI
keyPassword=KURUM_KEY_PAROLASI
keyAlias=polisradyosu
storeFile=/tam/yol/egm-polis-radyosu.jks
```

> `android/app/build.gradle.kts` dosyası `android/key.properties` dosyasını **otomatik olarak algılayıp** release imzalamayı etkinleştirecek şekilde hazırdır. Ek Gradle düzenlemesi gerekmez.

---

## 4. İmzalı Google Play Paketini (`.aab`) Üretme
Proje ana dizininde aşağıdaki komutları çalıştırın:

```bash
flutter clean
flutter pub get
flutter build appbundle --release
```

Üretilen mağaza paketi:
```text
build/app/outputs/bundle/release/app-release.aab
```

*(İsteğe bağlı olarak kurum içi test için imzalı APK üretmek isterseniz: `flutter build apk --release`)*

---

## 5. Google Play Console Yükleme Adımları

1. **Google Play Console** → **Uygulama oluştur** → Uygulama adı: `Türkiye Polis Radyosu`, Varsayılan dil: `Türkçe`, Tür: `Uygulama`, Ücretsiz.
2. **Mağaza varlığı → Ana mağaza girişi:**
   - Metinleri `teslim_paketi/MAGAZA_METINLERI_VE_GIZLILIK.md` dosyasından kopyalayın.
   - Uygulama ikonu: `teslim_paketi/magaza_gorselleri/google_play_icon_512x512.png`
   - Öne çıkan görsel (Feature Graphic): `teslim_paketi/magaza_gorselleri/google_play_feature_graphic_1024x500.png`
   - Telefon ekran görüntüleri: Uygulamanın gerçek cihazda alınmış en az 2-4 adet dikey (1080x1920 veya benzeri) ekran görüntüsü.
3. **Uygulama içeriği (App Content) Beyanları:**
   - **Gizlilik Politikası:** Kurum sitesinde yayınlanacak gizlilik politikası URL'si (`teslim_paketi/MAGAZA_METINLERI_VE_GIZLILIK.md` içinde hazır metin mevcuttur).
   - **Reklamlar:** Hayır, uygulamamda reklam yok.
   - **Uygulama Erişimi:** Tüm işlevler giriş yapmadan (özel erişim olmadan) kullanılabilir.
   - **Devlet Uygulamaları (Government Apps):** Evet (Emniyet Genel Müdürlüğü resmi uygulaması — kurum doğrulama belgesi eklenebilir).
   - **Veri Güvenliği (Data Safety):** Uygulama hiçbir kişisel veri toplamaz ve üçüncü taraflarla paylaşmaz.
   - **Ön Plan Hizmeti İzinleri (Foreground Service Permissions):**
     - `FOREGROUND_SERVICE_MEDIA_PLAYBACK` → Canlı radyo yayınının ekran kapalıyken ve arka planda kesintisiz çalması için kullanılır. (İnceleme için kısa bir ekran kaydı eklemeniz önerilir.)
   - **Tam Zamanlı Alarmlar (`SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`):** Kullanıcının kendi seçtiği radyo programlarının başlangıcından 30 dakika önce yerel bildirim göndermek için kullanılır.
   - **Ses İzni (`RECORD_AUDIO`):** Ortam veya mikrofon kaydı **yapılmaz**. Yalnızca Android `Visualizer` API'si üzerinden çalan radyo yayınının canlı spektrum animasyonunu çizmek için kullanılır; kullanıcı izin vermezse uygulama normal çalışmaya devam eder.
4. **Üretim (Production) → Yeni sürüm oluştur:**
   - `build/app/outputs/bundle/release/app-release.aab` dosyasını yükleyin.
   - Sürüm notlarını girin (örn: `Türkiye Polis Radyosu resmi mobil uygulaması — canlı yayın, TSM, frekanslar ve Android Auto desteği.`).
   - **İncelemeye gönder** butonuna tıklayın.
5. **Android Auto Etkinleştirme (Google Play Console):**
   - **Test ve sürüm → Gelişmiş ayarlar → Form faktörleri (Form factors)** bölümünden **Android Auto** seçeneğini ekleyin.
   - Uygulamada `automotive_app_desc.xml`, `MediaBrowserService` (Ulusal Yayın ve TSM Yayını tarama listesi), direksiyon tuşları ve Google Asistan sesli arama (`playFromSearch`) halihazırda yapılandırılmıştır.
   - *Not:* Test APK'sını araçta Play Store dışından denemek için telefonunuzda **Android Auto Ayarları → Sürüm numarasına 10 kez dokun → Geliştirici Ayarları → Bilinmeyen kaynaklar** seçeneğini açabilirsiniz. Play Store'dan yüklendiğinde bu ayara gerek kalmaz.

---

## 6. Yeni Sürüm Güncellemelerinde
Yeni bir güncelleme çıkarken `pubspec.yaml` dosyasındaki `version: 1.1.0+2` satırını artırın (ör. `1.1.1+3`), ardından tekrar `flutter build appbundle --release` çalıştırın.
