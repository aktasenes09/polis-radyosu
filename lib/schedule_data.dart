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

const List<String> trafficTips = [
  'Emniyet kemeri trafikteki can yeleğimizdir!',
  'Trafikte bir anlık dikkatsizlik, ömür boyu pişmanlık olmasın.',
  'Hız sınırlarına uyalım, sevdiklerimize sağlıkla ulaşalım.',
  'Araç kullanırken cep telefonuyla ilgilenmeyelim.',
  'Yaya geçitlerinde öncelik her zaman yayalarındır.',
  'Uykusuz ve yorgun araç kullanmak en büyük risktir, mola verin.',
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
