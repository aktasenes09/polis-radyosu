# BİLGİ NOTU

**TARİH:** 25/12/2026  
**KONU:** Türkiye Polis Radyosu Yeni Nesil Mobil Uygulamasının Geliştirilmesi ve Mevcut Uygulama ile Karşılaştırmalı Değerlendirmesi

---

## 1. AMAÇ VE KAPSAM

Emniyet Genel Müdürlüğümüzün vatandaşlarımızla doğrudan ve kesintisiz iletişim kanallarından biri olan **Türkiye Polis Radyosu**’nun (*“Huzurun ve Güvenin Sesi”*) dijital erişilebilirliğini, kurumsal görsel bütünlüğünü, yayın kararlılığını ve kullanıcı deneyimini çağdaş standartlara taşımak amacıyla yeni nesil mobil uygulama (**Android ve iOS uyumlu tek kaynak kodlu Flutter mimarisi**) geliştirilmiştir.

Bu bilgi notunda; mevcut resmî mobil uygulama ile geliştirilen yeni sürüm (**v1.2.0**) arasındaki somut farklar, kullanıcı geri bildirimleri doğrultusunda yapılan iyileştirmeler ve kurumsal mağaza (Google Play Store / Apple App Store) teslimine yönelik teknik hazırlıklar karşılaştırmalı olarak arz edilmektedir.

---

## 2. MEVCUT UYGULAMA İLE YENİ UYGULAMANIN KARŞILAŞTIRMALI DEĞERLENDİRMESİ

| Değerlendirme Alanı | Mevcut Resmî Uygulama | Geliştirilen Yeni Uygulama (v1.2.0) |
| :--- | :--- | :--- |
| **Kurumsal Tasarım ve Arayüz** | Açık gri dokulu statik arayüz; düşük kontrastlı çizgisel butonlar; alt sosyal medya ikonlarında tutarsız görsel dil. | Kurumsal lacivert/gece mavisi modern tasarım, yüksek okunabilirlik, tek ekrana sığan kompakt yerleşim, şeffaf resmî logo ve tek seferlik akıcı açılış (zoom-in) animasyonu. |
| **Canlı Yayın ve Kanal Geçişi** | Ulusal Yayın ve TSM Yayını iki ayrı statik ikon şeklinde; hangi kanalın aktif olduğu ve yayının bağlanıp bağlanmadığı ekrandan net anlaşılmamaktadır. | Oynat butonu altında tek dokunuşlu **Ulusal Yayın / TSM Yayını** geçiş anahtarı; ortalanmış **CANLI YAYIN** rozeti (yayın yokken kırmızı, yayın akışı başladığında **yeşil dış çemberli** canlı durum göstergesi). |
| **Görsel Geri Bildirim ve Oynatıcı** | Sabit oynat butonu; canlı ses akışını gösteren görsel geri bildirim yoktur. | Oynat butonu çevresinde **gerçek zamanlı sese duyarlı (FFT) dairesel ve yatay spektrum görselleştirici**; yükleme/bağlantı durumu bildirimi. |
| **Ses Denetimi** | Yalnızca iki adet kademeli ses kısma/açma butonu bulunmaktadır. | Sürüklenebilir hassas **ses çubuğu (volume bar)** ve tek dokunuşla sessize alma/açma kontrolü. |
| **Anlık Program ve Kanal Bilgisi** | Ana ekranda o an yayında olan program veya kanal açıklaması yer almamaktadır. | Ulusal Yayında **“Şu An Çalıyor”** canlı program bilgisi; TSM Yayınında sabit **“TSM / 94.4 Ankara Radyosu”** açıklaması; kilit ekranı ve bildirim çubuğunda güncel yayın bilgisi. |
| **Frekanslar Ekranı** | İl ve ilçeler düz listede karışık sıralanmıştır; üst arama kutusu (*“Ara..”*) telefonun durum çubuğuyla (saat/bildirim alanı) çakışmaktadır; favori veya harita desteği yoktur. | `polisradyosu.pol.tr` kaynaklı **192 il/ilçe FM frekansı**, il/ilçe bazlı Türkçe karakter uyumlu anlık arama, **Favori Frekanslar** listesi, **Türkiye Frekans Haritası** ve güvenli ekran kenar boşluğu (*SafeArea*) koruması. |
| **Programlar, Yayın Akışı ve Hatırlatıcı** | Uygulama içinde haftalık/günlük yayın akışı, program tanıtımları ve program hatırlatıcısı bulunmamaktadır. | **Programlar** sekmesi, gün seçmeli **7 Günlük Yayın Akışı** ve seçilen program başlamadan **30 dakika önce** telefon bildirimi gönderen (zil ikonunda kırmızı uyarı noktalı) **Hatırlatıcı** sistemi. |
| **Trafik Güvenliği Bilgilendirmesi** | En altta tek satır sabit *“Kurallara uymak hayat kurtarır.”* metni yer almaktadır. | 2918 sayılı Karayolları Trafik Kanunu güncel kural ve cezalarından derlenen **33 adet bilgilendirici trafik uyarısı**; ana ekranda 7 saniyede bir otomatik dönüşüm ve tıklandığında aranabilir detaylı bilgilendirme penceresi. |
| **Sosyal Medya ve İletişim** | Ana ekranda yer kaplayan 5 ayrı buton (WhatsApp, Instagram, Facebook, YouTube, X); **NSosyal** yer almamaktadır. | Ana ekranı sadeleştiren **“Sosyal Medyada Biz”** açılır penceresi; WhatsApp yayın hattı (`+90 552 155 00 06`), Instagram, Facebook, X, YouTube ve **NSosyal** (`/polisradyosutr`) hesaplarına tek dokunuşla erişim. |
| **Araç İçi Kullanım (Araç Ekranı)** | Araç içi multimedya sistemleri desteği bulunmamaktadır. | **Android Auto** (araç ekranında Ulusal/TSM kanal listesi, direksiyon tuşlarıyla kanal değişimi, sesli komut) ve **Apple CarPlay** (yerel Swift istasyon listesi ve *Şimdi Çalınıyor* arayüzü) desteği. |
| **Ekran Uyumu ve Cihaz Desteği** | Farklı ekran oranlarında üst çubuk taşmaları (durum çubuğu çakışması) ve yalnızca dikey kullanım. | Tüm telefon ve tablet ekranlarına, **yatay (landscape)** ve **dikey** kullanıma tam duyarlı tasarım; tüm Android başlatıcılarında (Samsung S23/S24/S26 dahil) köşe kırpılması yapmayan **uyarlanabilir (adaptive) uygulama ikonu**. |

---

## 3. GELİŞTİRİLEN TEMEL YENİLİKLER VE TEKNİK İYİLEŞTİRMELER

### 3.1. Kesintisiz Yayın Altyapısı ve Cihaz Uyumluluğu
- **Doğrudan Yerel HTTPS Akışı:** Yayın bağlantıları (`https://m.egm.gov.tr:8093/;` Ulusal Yayın ve `https://m.egm.gov.tr:8095/;` TSM Yayını) aracı yerel vekil sunucu kullanılmadan doğrudan işletim sisteminin yerel medya motoru (Android ExoPlayer / iOS AVPlayer) ve sistem sertifika deposu üzerinden çalıştırılarak farklı telefon modellerinde yaşanan bağlantı uyumsuzlukları giderilmiştir.
- **Kesintilere Karşı Akıllı Koruma:** Genişletilmiş ses tamponu, yedek yayın adresi dönüşümü (`/;` → `/`), 12 saniyelik donma gözetleyicisi (*watchdog*), kademeli otomatik yeniden bağlanma, ekran kapalıyken yayın kopmasını önleyen `WakeLock` / `WifiLock` desteği ve kullanıcıya pil kısıtlamasını kaldırma kolaylığı entegre edilmiştir.
- **Standart Arka Plan Medya Servisi:** Doğrudan `audio_service` mimarisine geçilerek kilit ekranı, bildirim çubuğu, Bluetooth kulaklık, direksiyon kumandaları ve araç ekranları ile tam eşzamanlı çalışma sağlanmıştır.

### 3.2. Vatandaş Odaklı Bilgilendirme ve Etkileşim Özellikleri
- **Canlı Yayın Akışı ve 30 Dakika Öncesi Hatırlatıcı:** Vatandaşlar haftalık yayın çizelgesini gün gün inceleyebilmekte, takip etmek istedikleri programlar için tek dokunuşla hatırlatıcı kurabilmektedir. Yayın saatine 30 dakika kala telefon bildirimi düşmekte ve uygulama içindeki zil simgesinde kırmızı bildirim noktası belirmektedir.
- **Dinamik Trafik Bilinci Modülü:** Ana ekrandaki sabit slogan yerine, güncel Karayolları Trafik Kanunu maddeleri ve yaptırımlarından özetlenen 33 farklı trafik güvenliği uyarısı periyodik olarak sunulmakta; kullanıcılar tüm kuralları uygulama içinde arayıp inceleyebilmektedir.
- **Gelişmiş Frekans Rehberi ve Harita:** 192 il ve ilçe frekansı (Ankara 94.4 TSM dahil) hem ana ekrandan hem sol menüden erişilebilir kılınmış, Türkçe büyük/küçük harf duyarlı arama, favori listesi ve Türkiye frekans haritası eklenmiştir.

### 3.3. Araç İçi Güvenli Dinleme (Android Auto & Apple CarPlay)
- **Android Auto:** `MediaBrowserService` ve `automotive_app_desc.xml` entegrasyonu ile sürücüler telefonlarına dokunmadan araç ekranından **Ulusal Yayın** ve **TSM Yayını** arasında geçiş yapabilmekte, direksiyon tuşlarıyla kanalı değiştirebilmekte ve Google Asistan sesli komutlarıyla yayını başlatabilmektedir.
- **Apple CarPlay:** Yerel Swift (`CarPlaySceneDelegate.swift`) mimarisiyle araç ekranında kanal listesi, *Şimdi Çalınıyor* kontrolleri ve telefon kilitliyken doğrudan oynatma desteği hazır hale getirilmiştir.

### 3.4. Kurumsal Güvenlik, Gizlilik ve Sürdürülebilirlik
- **Sıfır Kişisel Veri Toplama:** Uygulama herhangi bir üyelik, giriş, konum, rehber, kimlik bilgisi veya üçüncü taraf izleme/reklam aracı içermez; KVKK ile Google Play Veri Güvenliği ve Apple App Privacy gereksinimlerine tam uyumludur.
- **Yayın Kaydı Bulunmaması:** Kurumsal değerlendirme ve telif/güvenlik hassasiyetleri doğrultusunda yerel ses kaydı ve dosya paylaşım özellikleri uygulamadan tamamen çıkarılmıştır.
- **Sürdürülebilir Güncelleme Altyapısı:** Sabit kurumsal imzalama altyapısı ile sonraki sürümler kullanıcıların uygulamayı silmesine gerek kalmadan doğrudan güncelleme olarak kurulabilmektedir.

---

## 4. MAĞAZA YAYINLAMA VE TESLİM HAZIRLIĞI

Bilgi Teknolojileri ve Haberleşme Daire Başkanlığı tarafından **Google Play Store** ve **Apple App Store** kurumsal hesaplarına doğrudan yüklenebilmesi için eksiksiz teslim paketi (`teslim_paketi/`) hazırlanmıştır:
- **Tek Kaynak Kod:** Android ve iOS projelerinin tamamı (Flutter 3.x),
- **Mağaza Görselleri:** Google Play `512×512` ikon, `1024×500` öne çıkan görsel ve Apple App Store `1024×1024` alfa kanalsız ikon,
- **Kurumsal Kılavuzlar ve Metinler:** Adım adım Android (`.aab` kurumsal keystore imzalama) ve iOS (Xcode arşivleme ve Apple CarPlay Audio yetki başvurusu) kılavuzları, hazır mağaza açıklamaları ve Gizlilik Politikası taslağı.

---

## 5. SONUÇ VE ARZ

Geliştirilen **Türkiye Polis Radyosu Yeni Nesil Mobil Uygulaması (v1.2.0)**; mevcut uygulamaya kıyasla çağdaş kurumsal tasarımı, kesintisiz yayın mimarisi, günlük yayın akışı ve hatırlatıcı modülü, dinamik trafik güvenliği bilgilendirmeleri, il/ilçe haritalı frekans rehberi, NSosyal dahil tüm resmî sosyal medya entegrasyonu ile **Android Auto ve Apple CarPlay** desteği sayesinde Türkiye Polis Radyosu’nun erişimini ve vatandaş memnuniyetini önemli ölçüde artıracak niteliktedir.

Uygulamanın Bilgi Teknolojileri ve Haberleşme Daire Başkanlığı koordinesinde kurumsal mağaza hesaplarından yayımlanması hususunu yüksek takdir ve tensiplerinize arz ederim.
