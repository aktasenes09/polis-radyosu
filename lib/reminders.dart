import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'schedule_data.dart';

class ReminderService {
  static const _prefsKey = 'program_reminders_v1';
  static const _channelId = 'tr.gov.egm.polis_radyosu.reminders';
  static const _channelName = 'Program Hatırlatıcıları';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Set<String> _reminderIds = {};

  Set<String> get reminderIds => Set.unmodifiable(_reminderIds);

  Future<void> init(SharedPreferences prefs) async {
    _reminderIds = (prefs.getStringList(_prefsKey) ?? []).toSet();
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    } catch (_) {}

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidInit, iOS: iosInit);
    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {}
  }

  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();
    } else if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  int _notifId(ScheduleSlot slot) => slot.weekday * 100 + slot.startHour;

  /// Programın bir sonraki yayın başlangıç tarih/saatini hesaplar.
  DateTime nextOccurrence(ScheduleSlot slot, [DateTime? now]) {
    final base = now ?? DateTime.now();
    var daysUntil = (slot.weekday - base.weekday) % 7;
    var target = DateTime(
      base.year,
      base.month,
      base.day + daysUntil,
      slot.startHour,
      0,
    );
    if (!target.isAfter(base)) {
      target = target.add(const Duration(days: 7));
    }
    return target;
  }

  /// Program başlamadan 30 dakika önceki bildirim zamanını hesaplar.
  tz.TZDateTime _nextReminderTime(ScheduleSlot slot) {
    final now = tz.TZDateTime.now(tz.local);
    var daysUntil = (slot.weekday - now.weekday) % 7;
    var start = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day + daysUntil,
      slot.startHour,
      0,
    );
    var fire = start.subtract(const Duration(minutes: 30));
    if (!fire.isAfter(now)) {
      fire = fire.add(const Duration(days: 7));
    }
    return fire;
  }

  /// Herhangi bir hatırlatıcı 30 dakika veya daha yakın mı (çan kırmızı noktası).
  bool hasUpcomingSoon([DateTime? now]) {
    final current = now ?? DateTime.now();
    for (final id in _reminderIds) {
      final slot = findSlotById(id);
      if (slot == null) continue;
      final start = nextOccurrence(slot, current);
      final diff = start.difference(current);
      if (!diff.isNegative && diff <= const Duration(minutes: 30)) {
        return true;
      }
    }
    return false;
  }

  bool isReminderSet(ScheduleSlot slot) => _reminderIds.contains(slot.id);

  Future<bool> toggleReminder(
    ScheduleSlot slot,
    SharedPreferences prefs,
  ) async {
    if (_reminderIds.contains(slot.id)) {
      await removeReminder(slot, prefs);
      return false;
    } else {
      await addReminder(slot, prefs);
      return true;
    }
  }

  Future<void> addReminder(ScheduleSlot slot, SharedPreferences prefs) async {
    await _requestPermissions();
    _reminderIds.add(slot.id);
    await prefs.setStringList(_prefsKey, _reminderIds.toList());

    if (!_initialized) return;
    final fireTime = _nextReminderTime(slot);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription:
            'Seçtiğiniz Türkiye Polis Radyosu programları başlamadan 30 dakika önce hatırlatır.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    try {
      await _plugin.zonedSchedule(
        id: _notifId(slot),
        title: 'Program Başlıyor: ${slot.title}',
        body:
            '${dayNames[slot.weekday - 1]} ${slot.startLabel} yayınına 30 dakika kaldı. Türkiye Polis Radyosu!',
        scheduledDate: fireTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          id: _notifId(slot),
          title: 'Program Başlıyor: ${slot.title}',
          body:
              '${dayNames[slot.weekday - 1]} ${slot.startLabel} yayınına 30 dakika kaldı. Türkiye Polis Radyosu!',
          scheduledDate: fireTime,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      } catch (_) {}
    }
  }

  Future<void> removeReminder(
    ScheduleSlot slot,
    SharedPreferences prefs,
  ) async {
    _reminderIds.remove(slot.id);
    await prefs.setStringList(_prefsKey, _reminderIds.toList());
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _notifId(slot));
    } catch (_) {}
  }

  List<ScheduleSlot> getActiveSlotsSorted() {
    final now = DateTime.now();
    final list = _reminderIds
        .map(findSlotById)
        .whereType<ScheduleSlot>()
        .toList();
    list.sort((a, b) => nextOccurrence(a, now).compareTo(nextOccurrence(b, now)));
    return list;
  }

  String remainingLabel(ScheduleSlot slot) {
    final now = DateTime.now();
    final diff = nextOccurrence(slot, now).difference(now);
    if (diff.inMinutes <= 30) {
      return '${diff.inMinutes.clamp(1, 30)} dk sonra başlıyor!';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} saat ${diff.inMinutes % 60} dk kaldı';
    }
    return '${diff.inDays} gün ${diff.inHours % 24} saat kaldı';
  }
}
