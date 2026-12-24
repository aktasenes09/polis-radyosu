class ScheduleSlot {
  final int weekday; // 1 = Pazartesi .. 7 = Pazar (DateTime.monday..sunday)
  final int startHour; // 0..23
  final int endHour; // 1..24
  final String title;
  final bool isMusicPool;

  const ScheduleSlot({
    required this.weekday,
    required this.startHour,
    required this.endHour,
    required this.title,
    this.isMusicPool = false,
  });

  String get id => '${weekday}_$startHour';

  String get timeRange {
    final s = '${startHour.toString().padLeft(2, '0')}:00';
    final e = '${(endHour % 24).toString().padLeft(2, '0')}:00';
    return '$s - $e';
  }

  String get startLabel => '${startHour.toString().padLeft(2, '0')}:00';
}

const List<String> dayNames = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

const List<String> dayShortNames = [
  'Pzt',
  'Sal',
  'Çar',
  'Per',
  'Cum',
  'Cmt',
  'Paz',
];

class TrafficRuleAlert {
  final String article;
  final String shortBanner;
  final String title;
  final String fine;
  final String discountedFine;
  final String extra;

  const TrafficRuleAlert({
    required this.article,
    required this.shortBanner,
    required this.title,
    required this.fine,
    required this.discountedFine,
    required this.extra,
  });
}

const List<TrafficRuleAlert> trafficRuleAlerts = [
  TrafficRuleAlert(
    article: 'Md. 78/1-a',
    shortBanner: 'Emniyet kemeri takmamak: 2.500 TL ceza ve 15 ceza puanı!',
    title: 'Emniyet Kemeri Kullanmamak',
    fine: '2.500 TL',
    discountedFine: '1.875 TL',
    extra: '15 ceza puanı • 1 yılda 4+ ihlalde her seferinde 30 gün ehliyet geri alma',
  ),
  TrafficRuleAlert(
    article: 'Md. 73/c',
    shortBanner: 'Seyir halinde elle cep telefonu kullanmak: 5.000 TL\'den 20.000 TL\'ye kadar ceza!',
    title: 'Seyir Halinde Cep Telefonu Kullanmak',
    fine: '5.000 / 10.000 / 20.000 TL',
    discountedFine: '3.750 / 7.500 / 15.000 TL',
    extra: '10 ceza puanı • 1 yılda 3+ ihlalde 30 gün ehliyet geri alma',
  ),
  TrafficRuleAlert(
    article: 'Md. 47/1-b',
    shortBanner: 'Kırmızı ışıkta geçmek: 1. ihlalde 5.000 TL, tekrarda 80.000 TL ve ehliyet iptali!',
    title: 'Kırmızı Işık Kuralına Uymamak',
    fine: '5.000 – 80.000 TL',
    discountedFine: '3.750 – 60.000 TL',
    extra: '20 ceza puanı • 1 yılda 3. ihlalde 30 gün, 6. ihlalde ehliyet iptali',
  ),
  TrafficRuleAlert(
    article: 'Md. 48/5',
    shortBanner: 'Alkollü araç kullanmak: 25.000 TL\'den 150.000 TL\'ye ceza ve 6 ay – 5 yıl ehliyet geri alma!',
    title: 'Alkollü Araç Kullanmak (0,50 / 0,20 Promil Üstü)',
    fine: '25.000 / 50.000 / 150.000 TL',
    discountedFine: '18.750 / 37.500 / 112.500 TL',
    extra: '20 ceza puanı • 1. ihlalde 6 ay, 2. ihlalde 2 yıl, 3+ ihlalde 5 yıl ehliyet geri alma',
  ),
  TrafficRuleAlert(
    article: 'Md. 48/9',
    shortBanner: 'Alkol/uyuşturucu ölçümü yaptırmamak: 150.000 TL ceza ve 5 yıl ehliyet geri alma!',
    title: 'Alkol veya Uyuşturucu Ölçümünü Reddetmek',
    fine: '150.000 TL',
    discountedFine: '112.500 TL',
    extra: '20 ceza puanı • 5 yıl süreyle ehliyet geri alma',
  ),
  TrafficRuleAlert(
    article: 'Md. 48/8',
    shortBanner: 'Uyuşturucu veya uyarıcı maddeyle araç kullanmak: 150.000 TL ceza ve ehliyet iptali!',
    title: 'Uyuşturucu / Uyarıcı Madde Etkisinde Araç Sürmek',
    fine: '150.000 TL',
    discountedFine: '112.500 TL',
    extra: 'Sürücü belgesi iptal edilir',
  ),
  TrafficRuleAlert(
    article: 'Md. 51/2-a',
    shortBanner: 'Yerleşim içi hız aşımı: 2.000 TL\'den 30.000 TL\'ye ceza ve 90 güne kadar ehliyet geri alma!',
    title: 'Yerleşim Yeri İçinde Hız Sınırını Aşmak',
    fine: '2.000 – 30.000 TL',
    discountedFine: '1.500 – 22.500 TL',
    extra: '46+ km/s aşımında 30–90 gün ehliyet geri alma',
  ),
  TrafficRuleAlert(
    article: 'Md. 51/2-b',
    shortBanner: 'Yerleşim dışı hız aşımı: 2.000 TL\'den 30.000 TL\'ye ceza; 51+ km/s aşımında ehliyete el koyma!',
    title: 'Yerleşim Yeri Dışında Hız Sınırını Aşmak',
    fine: '2.000 – 30.000 TL',
    discountedFine: '1.500 – 22.500 TL',
    extra: '51+ km/s aşımında 30–90 gün ehliyet geri alma',
  ),
  TrafficRuleAlert(
    article: 'Md. 46/2-g',
    shortBanner: 'Makas atmak (ardı ardına tehlikeli şerit değiştirme): 90.000 TL ceza ve 60 gün men!',
    title: 'Trafiği Tehlikeye Sokacak Şekilde Makas Atmak',
    fine: '90.000 TL',
    discountedFine: '67.500 TL',
    extra: '60 gün ehliyet geri alma ve 60 gün trafikten men • 5 yılda tekrarda iptal',
  ),
  TrafficRuleAlert(
    article: 'Md. 46/4',
    shortBanner: 'Trafikte saldırı amaçlı ısrarlı takip veya araçtan inmek: 180.000 TL ceza ve 60 gün men!',
    title: 'Saldırı Amacıyla Israrlı Takip veya Araçtan İnme',
    fine: '180.000 TL',
    discountedFine: '135.000 TL',
    extra: '60 gün ehliyet geri alma, 60 gün trafikten men • TCK adli işlem',
  ),
  TrafficRuleAlert(
    article: 'Md. 67/1-d',
    shortBanner: 'Karayolunda drift / el freniyle ani yön değiştirme: 140.000 TL ceza ve 60 gün men!',
    title: 'Drift / El Freni ile Ani Yön Değiştirme',
    fine: '140.000 TL',
    discountedFine: '105.000 TL',
    extra: '60 gün ehliyet geri alma • 5 yılda 2. ihlalde ehliyet iptali',
  ),
  TrafficRuleAlert(
    article: 'Md. 46/2-j-1',
    shortBanner: 'Otoyol veya şehirlerarası bölünmüş yolda ters yön: 90.000 TL ceza ve 60 gün men!',
    title: 'Otoyolda / Bölünmüş Yolda Ters İstikamette Sürmek',
    fine: '90.000 TL',
    discountedFine: '67.500 TL',
    extra: '60 gün ehliyet geri alma ve 60 gün trafikten men • TCK 179/2',
  ),
  TrafficRuleAlert(
    article: 'Md. 46/2-f',
    shortBanner: 'Zorunlu hal dışında emniyet şeridini kullanmak: 20.000 TL ceza!',
    title: 'Emniyet Şeridi ve Banket İhlali',
    fine: '20.000 TL',
    discountedFine: '15.000 TL',
    extra: 'Emniyet şeritleri yalnızca acil durum ve görevli araçlar içindir',
  ),
  TrafficRuleAlert(
    article: 'Md. 55/1-c-1',
    shortBanner: 'Ambulans veya itfaiyeye yol vermemek: 46.000 TL ceza, 30 gün ehliyet geri alma!',
    title: 'Ambulans ve İtfaiye Araçlarına Yol Vermemek',
    fine: '46.000 TL',
    discountedFine: '34.500 TL',
    extra: '15 ceza puanı • 30 gün ehliyet geri alma ve 30 gün trafikten men',
  ),
  TrafficRuleAlert(
    article: 'Md. 74/b',
    shortBanner: 'Yaya ve okul geçitlerinde yayalara ilk geçiş hakkını vermemek: 5.662 TL ceza!',
    title: 'Yaya ve Okul Geçitlerinde Öncelik Vermemek',
    fine: '5.662 TL',
    discountedFine: '4.246,50 TL',
    extra: '20 ceza puanı • Öncelik hayatın, öncelik yayanın',
  ),
  TrafficRuleAlert(
    article: 'Md. 56/1-c',
    shortBanner: 'Öndeki aracı yakın takip etmek (güvenli mesafeyi bırakmamak): 5.000 TL ceza!',
    title: 'Güvenli Takip Mesafesine Uymamak (Yakın Takip)',
    fine: '5.000 TL',
    discountedFine: '3.750 TL',
    extra: '20 ceza puanı',
  ),
  TrafficRuleAlert(
    article: 'Md. 67/1-c',
    shortBanner: 'Dönüş ve şerit değiştirmelerde sinyal vermemek: 2.719 TL ceza ve 20 ceza puanı!',
    title: 'Sinyal Vermeden Dönüş veya Şerit Değiştirme',
    fine: '2.719 TL',
    discountedFine: '2.039,25 TL',
    extra: '20 ceza puanı',
  ),
  TrafficRuleAlert(
    article: 'Md. 78/8',
    shortBanner: '15 yaş altı çocukta koruyucu sistem (oto koltuğu/kemer) kullanmamak: 5.000 TL ceza!',
    title: 'Çocuk Koruyucu Sistemlerini Kullanmamak',
    fine: '5.000 TL',
    discountedFine: '3.750 TL',
    extra: 'Koruyucu tertibat takılmadan aracın seyrine izin verilmez',
  ),
  TrafficRuleAlert(
    article: 'Md. 78/1-b',
    shortBanner: 'Motosiklet ve bisiklette kask takmamak: 2.500 TL\'den 10.000 TL\'ye kadar ceza!',
    title: 'Koruma Başlığı (Kask) ve Gözlüğü Takmamak',
    fine: '2.500 / 5.000 / 10.000 TL',
    discountedFine: '1.875 / 3.750 / 7.500 TL',
    extra: '15 ceza puanı • Kask takılmadan seyre izin verilmez',
  ),
  TrafficRuleAlert(
    article: 'Md. 66/1-f',
    shortBanner: 'Motosikletle tek teker / akrobatik sürüş: 46.000 TL ceza ve 60 gün ehliyet geri alma!',
    title: 'Motosikletle Akrobatik Hareketler Yapmak',
    fine: '46.000 TL',
    discountedFine: '34.500 TL',
    extra: '60 gün ehliyet geri alma ve 60 gün trafikten men',
  ),
  TrafficRuleAlert(
    article: 'Md. 47/4',
    shortBanner: 'Trafik polisinin "DUR" ikazına uymayıp kaçmak: 200.000 TL ceza ve 60 gün men!',
    title: 'Denetimlerde Dur İkazına Uymayarak Kaçmak',
    fine: '200.000 TL',
    discountedFine: '150.000 TL',
    extra: '60 gün ehliyet geri alma ve 60 gün trafikten men • TCK 179',
  ),
  TrafficRuleAlert(
    article: 'Md. 36/3-a',
    shortBanner: 'Ehliyetsiz motorlu araç kullanmak: 40.000 TL ceza (araç sahibine de 40.000 TL)!',
    title: 'Sürücü Belgesiz Araç Kullanmak',
    fine: '40.000 TL',
    discountedFine: '30.000 TL',
    extra: 'Sürücü araç kullanmaktan men edilir; araç sahibine ayrıca ceza kesilir',
  ),
  TrafficRuleAlert(
    article: 'Md. 36/3-b',
    shortBanner: 'Ehliyeti geri alındığı veya iptal edildiği halde araç sürmek: 200.000 TL ceza!',
    title: 'Geri Alınmış / İptal Edilmiş Ehliyetle Araç Sürmek',
    fine: '200.000 TL',
    discountedFine: '150.000 TL',
    extra: 'Araç sahibine ayrıca 40.000 TL ceza uygulanır',
  ),
  TrafficRuleAlert(
    article: 'Md. 23/3-c',
    shortBanner: 'Plakanın okunmasını engelleyecek değişiklik veya sahte plaka: 140.000 TL ceza!',
    title: 'Plakada Değişiklik Yapmak veya Sahte Plaka Kullanmak',
    fine: '140.000 / 280.000 TL',
    discountedFine: '105.000 / 210.000 TL',
    extra: '30–60 gün trafikten men • Sahte plakada TCK 204 adli işlem',
  ),
  TrafficRuleAlert(
    article: 'Md. 26/2',
    shortBanner: 'Yetkisiz çakar veya siren takıp kullanmak: 173.392 TL ceza ve 30 gün men!',
    title: 'İzin Verilmeyen Araca Çakar / Siren Takmak',
    fine: '173.392 / 346.785 TL',
    discountedFine: '130.044 / 260.088,75 TL',
    extra: '30–60 gün ehliyet geri alma, 30–60 gün men ve cihazlara el koyma',
  ),
  TrafficRuleAlert(
    article: 'Md. 32/3-b',
    shortBanner: 'Çevreyi rahatsız edecek gürültülü teknik değişiklik (egzoz vb.): 16.000 TL ceza!',
    title: 'Mevzuata Aykırı Gürültülü Teknik Değişiklik',
    fine: '16.000 TL',
    discountedFine: '12.000 TL',
    extra: '30 gün trafikten men • Mevzuata uygun hale getirilmeden teslim edilmez',
  ),
  TrafficRuleAlert(
    article: 'Md. 65/A',
    shortBanner: 'Zorunlu dönemde kış lastiği kullanmamak: 6.000 TL ceza ve 10 ceza puanı!',
    title: 'Zorunlu Dönemde Kış Lastiği Kullanmamak',
    fine: '6.000 TL',
    discountedFine: '4.500 TL',
    extra: '10 ceza puanı',
  ),
  TrafficRuleAlert(
    article: 'Md. 34/a',
    shortBanner: 'Muayenesiz araçla trafiğe çıkmak: 2.719 TL ceza (tekrarda 5.662 TL ve men)!',
    title: 'Muayenesi Yapılmamış Aracı Trafiğe Çıkarmak',
    fine: '2.719 TL',
    discountedFine: '2.039,25 TL',
    extra: '10 ceza puanı • Süresinde yaptırılmazsa trafikten men',
  ),
  TrafficRuleAlert(
    article: 'Md. 46/2-n-2',
    shortBanner: 'Otoyol, köprü veya tünelde konvoyla trafiği durdurmak: 180.000 TL ve 120 gün men!',
    title: 'Konvoy / Keyfi Hareketle Trafiği Engellemek',
    fine: '90.000 – 180.000 TL',
    discountedFine: '67.500 – 135.000 TL',
    extra: '60–120 gün ehliyet geri alma ve trafikten men',
  ),
  TrafficRuleAlert(
    article: 'Md. 81/1-d-3',
    shortBanner: 'Ölümlü/yaralanmalı kaza yerinden izinsiz ayrılmak: 46.000 TL, 2 yıl ehliyet geri alma ve hapis!',
    title: 'Kaza Yerinden İzinsiz Ayrılmak',
    fine: '46.000 TL',
    discountedFine: '34.500 TL',
    extra: '20 ceza puanı • Ölümlü/yaralanmalı kazada 2 yıl ehliyet geri alma ve 1–3 yıl hapis',
  ),
  TrafficRuleAlert(
    article: 'Md. 61/1-o',
    shortBanner: 'Engelli park yerine park etmek: 2.492 TL ceza ve aracın çekilmesi!',
    title: 'Engelli Park Yerine Park Etmek',
    fine: '2.492 TL',
    discountedFine: '1.869 TL',
    extra: '10 ceza puanı • Araç trafik kolluğunca kaldırılabilir',
  ),
  TrafficRuleAlert(
    article: 'Ek-20',
    shortBanner: 'Trafik kural ihlalini özendiren görüntüleri sosyal medyada yaymak ve övmek: 25.000 TL ceza!',
    title: 'Trafik Kural İhlalini Sosyal Medyada Özendirmek',
    fine: '25.000 TL',
    discountedFine: '18.750 TL',
    extra: 'Basın, yayın, internet ve sosyal medya paylaşımlarını kapsar',
  ),
  TrafficRuleAlert(
    article: 'Md. 118',
    shortBanner: '1 yılda 100 ceza puanını doldurmak: 1. defada 2 ay, 2. defada 4 ay, 3. defada iptal!',
    title: '1 Yıl İçinde 100 Ceza Puanını Doldurmak',
    fine: 'Ehliyet Yaptırımı',
    discountedFine: '—',
    extra: '1. defada 2 ay + eğitim, 2. defada 4 ay + psikoteknik, 3. defada daimi iptal',
  ),
];

List<ScheduleSlot> _nightPool(int day) => [
      ScheduleSlot(weekday: day, startHour: 23, endHour: 24, title: 'YAPAY ZEKA TÜRKÜLERİ', isMusicPool: true),
      ScheduleSlot(weekday: day, startHour: 0, endHour: 1, title: 'ARABESK YAVAŞ', isMusicPool: true),
      ScheduleSlot(weekday: day, startHour: 1, endHour: 2, title: 'GÜNCEL SLOW', isMusicPool: true),
      ScheduleSlot(weekday: day, startHour: 2, endHour: 3, title: 'THM YAVAŞ', isMusicPool: true),
      ScheduleSlot(weekday: day, startHour: 3, endHour: 4, title: 'TSM YAVAŞ', isMusicPool: true),
      ScheduleSlot(weekday: day, startHour: 4, endHour: 5, title: 'YAPAY ZEKA TÜRKÜLERİ', isMusicPool: true),
      ScheduleSlot(weekday: day, startHour: 5, endHour: 6, title: 'THM HAREKETLİ', isMusicPool: true),
      ScheduleSlot(weekday: day, startHour: 6, endHour: 7, title: 'POP HAREKETLİ', isMusicPool: true),
    ];

final Map<int, List<ScheduleSlot>> weeklySchedule = {
  1: [
    const ScheduleSlot(weekday: 1, startHour: 7, endHour: 9, title: 'RADYO TADINDA'),
    const ScheduleSlot(weekday: 1, startHour: 9, endHour: 10, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 1, startHour: 10, endHour: 11, title: 'AH O ŞARKILAR'),
    const ScheduleSlot(weekday: 1, startHour: 11, endHour: 12, title: 'KAFA DENGİ'),
    const ScheduleSlot(weekday: 1, startHour: 12, endHour: 13, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 1, startHour: 13, endHour: 14, title: 'YOL ARKADAŞIM'),
    const ScheduleSlot(weekday: 1, startHour: 14, endHour: 15, title: 'ARABESK HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 1, startHour: 15, endHour: 16, title: 'SPORSEVER'),
    const ScheduleSlot(weekday: 1, startHour: 16, endHour: 17, title: 'KENTLER VE LEZZETLER'),
    const ScheduleSlot(weekday: 1, startHour: 17, endHour: 19, title: 'ÇEVRİMİÇİ'),
    const ScheduleSlot(weekday: 1, startHour: 19, endHour: 20, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 1, startHour: 20, endHour: 21, title: 'TOP 20 (TEKRAR)'),
    const ScheduleSlot(weekday: 1, startHour: 21, endHour: 22, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 1, startHour: 22, endHour: 23, title: 'POP HAREKETLİ', isMusicPool: true),
    ..._nightPool(1),
  ],
  2: [
    const ScheduleSlot(weekday: 2, startHour: 7, endHour: 9, title: 'RADYO TADINDA'),
    const ScheduleSlot(weekday: 2, startHour: 9, endHour: 10, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 2, startHour: 10, endHour: 11, title: 'CÜMLE ALEM'),
    const ScheduleSlot(weekday: 2, startHour: 11, endHour: 12, title: 'KAFA DENGİ'),
    const ScheduleSlot(weekday: 2, startHour: 12, endHour: 13, title: 'SİBERAY'),
    const ScheduleSlot(weekday: 2, startHour: 13, endHour: 14, title: 'BİR DEĞER BİR İNSAN'),
    const ScheduleSlot(weekday: 2, startHour: 14, endHour: 15, title: 'TSM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 2, startHour: 15, endHour: 16, title: 'TELDEN GÖNÜLE'),
    const ScheduleSlot(weekday: 2, startHour: 16, endHour: 17, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 2, startHour: 17, endHour: 19, title: 'ÇEVRİMİÇİ'),
    const ScheduleSlot(weekday: 2, startHour: 19, endHour: 20, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 2, startHour: 20, endHour: 21, title: 'HANGİMİZ SEVMEDİK'),
    const ScheduleSlot(weekday: 2, startHour: 21, endHour: 22, title: 'CANLI MİKROFON'),
    const ScheduleSlot(weekday: 2, startHour: 22, endHour: 23, title: 'KENTLER VE LEZZETLER (TEKRAR)'),
    ..._nightPool(2),
  ],
  3: [
    const ScheduleSlot(weekday: 3, startHour: 7, endHour: 9, title: 'RADYO TADINDA'),
    const ScheduleSlot(weekday: 3, startHour: 9, endHour: 10, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 3, startHour: 10, endHour: 11, title: 'DENİZİN KALBİ'),
    const ScheduleSlot(weekday: 3, startHour: 11, endHour: 12, title: 'KAFA DENGİ'),
    const ScheduleSlot(weekday: 3, startHour: 12, endHour: 13, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 3, startHour: 13, endHour: 14, title: 'RADYOM MUTFAKTA'),
    const ScheduleSlot(weekday: 3, startHour: 14, endHour: 15, title: 'THM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 3, startHour: 15, endHour: 16, title: "RETRO 90'LAR"),
    const ScheduleSlot(weekday: 3, startHour: 16, endHour: 17, title: 'KONUŞALIM MI? (TEKRAR)'),
    const ScheduleSlot(weekday: 3, startHour: 17, endHour: 19, title: 'ÇEVRİMİÇİ'),
    const ScheduleSlot(weekday: 3, startHour: 19, endHour: 20, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 3, startHour: 20, endHour: 21, title: 'İKİ DÜNYA BİR ŞARKI'),
    const ScheduleSlot(weekday: 3, startHour: 21, endHour: 22, title: 'ARABESK HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 3, startHour: 22, endHour: 23, title: 'BİR DEĞER BİR İNSAN (TEKRAR)'),
    ..._nightPool(3),
  ],
  4: [
    const ScheduleSlot(weekday: 4, startHour: 7, endHour: 9, title: 'RADYO TADINDA'),
    const ScheduleSlot(weekday: 4, startHour: 9, endHour: 10, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 4, startHour: 10, endHour: 11, title: 'SÖZ JANDARMADA'),
    const ScheduleSlot(weekday: 4, startHour: 11, endHour: 12, title: 'KAFA DENGİ'),
    const ScheduleSlot(weekday: 4, startHour: 12, endHour: 13, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 4, startHour: 13, endHour: 14, title: 'POZİTİF YAŞAM'),
    const ScheduleSlot(weekday: 4, startHour: 14, endHour: 15, title: 'POP NOSTALJİ', isMusicPool: true),
    const ScheduleSlot(weekday: 4, startHour: 15, endHour: 16, title: 'KAHVE MOLASI'),
    const ScheduleSlot(weekday: 4, startHour: 16, endHour: 17, title: 'YOL ARKADAŞIM (TEKRAR)'),
    const ScheduleSlot(weekday: 4, startHour: 17, endHour: 19, title: 'ÇEVRİMİÇİ'),
    const ScheduleSlot(weekday: 4, startHour: 19, endHour: 20, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 4, startHour: 20, endHour: 21, title: 'AŞKIN RİTMİ'),
    const ScheduleSlot(weekday: 4, startHour: 21, endHour: 22, title: 'TSM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 4, startHour: 22, endHour: 23, title: 'İKİ DÜNYA BİR ŞARKI (TEKRAR)'),
    ..._nightPool(4),
  ],
  5: [
    const ScheduleSlot(weekday: 5, startHour: 7, endHour: 9, title: 'RADYO TADINDA'),
    const ScheduleSlot(weekday: 5, startHour: 9, endHour: 10, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 5, startHour: 10, endHour: 11, title: 'CÜMLE ALEM'),
    const ScheduleSlot(weekday: 5, startHour: 11, endHour: 12, title: 'KAFA DENGİ'),
    const ScheduleSlot(weekday: 5, startHour: 12, endHour: 13, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 5, startHour: 13, endHour: 14, title: 'DIŞ HATLAR'),
    const ScheduleSlot(weekday: 5, startHour: 14, endHour: 15, title: 'YAPAY ZEKA TÜRKÜLERİ', isMusicPool: true),
    const ScheduleSlot(weekday: 5, startHour: 15, endHour: 16, title: 'SPORSEVER'),
    const ScheduleSlot(weekday: 5, startHour: 16, endHour: 17, title: 'GÜNCEL TRAFİK SAATİ'),
    const ScheduleSlot(weekday: 5, startHour: 17, endHour: 19, title: 'ÇEVRİMİÇİ'),
    const ScheduleSlot(weekday: 5, startHour: 19, endHour: 20, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 5, startHour: 20, endHour: 21, title: 'AZ Bİ CAZ'),
    const ScheduleSlot(weekday: 5, startHour: 21, endHour: 22, title: 'THM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 5, startHour: 22, endHour: 23, title: 'AŞKIN RİTMİ (TEKRAR)'),
    ..._nightPool(5),
  ],
  6: [
    const ScheduleSlot(weekday: 6, startHour: 7, endHour: 8, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 8, endHour: 9, title: 'TSM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 9, endHour: 10, title: 'THM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 10, endHour: 11, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 11, endHour: 12, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 12, endHour: 13, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 13, endHour: 15, title: 'AÇIK BÜFE'),
    const ScheduleSlot(weekday: 6, startHour: 15, endHour: 16, title: 'TÜRK DÜNYASI BULUŞMALARI'),
    const ScheduleSlot(weekday: 6, startHour: 16, endHour: 17, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 17, endHour: 18, title: 'TSM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 18, endHour: 19, title: 'HANGİMİZ SEVMEDİK (TEKRAR)'),
    const ScheduleSlot(weekday: 6, startHour: 19, endHour: 20, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 20, endHour: 21, title: 'RADYOM MUTFAKTA (TEKRAR)'),
    const ScheduleSlot(weekday: 6, startHour: 21, endHour: 22, title: 'YAPAY ZEKA TÜRKÜLERİ', isMusicPool: true),
    const ScheduleSlot(weekday: 6, startHour: 22, endHour: 23, title: 'RİTMİKS (TEKRAR)'),
    ..._nightPool(6),
  ],
  7: [
    const ScheduleSlot(weekday: 7, startHour: 7, endHour: 8, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 8, endHour: 9, title: 'TSM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 9, endHour: 10, title: 'THM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 10, endHour: 11, title: '7.GÜN'),
    const ScheduleSlot(weekday: 7, startHour: 11, endHour: 12, title: 'SEYAHAT GÜNLÜĞÜ'),
    const ScheduleSlot(weekday: 7, startHour: 12, endHour: 13, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 13, endHour: 14, title: 'KONUŞALIM MI?'),
    const ScheduleSlot(weekday: 7, startHour: 14, endHour: 15, title: 'GÜNCEL HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 15, endHour: 16, title: 'RİTMİKS'),
    const ScheduleSlot(weekday: 7, startHour: 16, endHour: 17, title: 'POP NOSTALJİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 17, endHour: 18, title: 'TOP 20'),
    const ScheduleSlot(weekday: 7, startHour: 18, endHour: 19, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 19, endHour: 20, title: 'POP HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 20, endHour: 21, title: 'ZAMAN MAKİNESİ'),
    const ScheduleSlot(weekday: 7, startHour: 21, endHour: 22, title: 'TSM HAREKETLİ', isMusicPool: true),
    const ScheduleSlot(weekday: 7, startHour: 22, endHour: 23, title: 'AZ Bİ CAZ (TEKRAR)'),
    ..._nightPool(7),
  ],
};

ScheduleSlot? findSlotById(String id) {
  for (final list in weeklySchedule.values) {
    for (final s in list) {
      if (s.id == id) return s;
    }
  }
  return null;
}

ScheduleSlot? getCurrentScheduleSlot([DateTime? now]) {
  final dt = now ?? DateTime.now();
  final list = weeklySchedule[dt.weekday] ?? const [];
  final h = dt.hour;
  for (final s in list) {
    if (h >= s.startHour && h < s.endHour) return s;
  }
  return null;
}

/// Programlar sekmesi için tekrar etmeyen özel programlar ve yayın gün/saatleri.
class ProgramGroup {
  final String name;
  final List<ScheduleSlot> slots;
  const ProgramGroup(this.name, this.slots);
}

List<ProgramGroup> getFeaturedPrograms() {
  final map = <String, List<ScheduleSlot>>{};
  for (var day = 1; day <= 7; day++) {
    for (final slot in weeklySchedule[day]!) {
      if (slot.isMusicPool) continue;
      final base = slot.title.replaceAll(' (TEKRAR)', '').trim();
      map.putIfAbsent(base, () => []).add(slot);
    }
  }
  final groups = map.entries
      .map((e) => ProgramGroup(e.key, e.value))
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));
  return groups;
}
