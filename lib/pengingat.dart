import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'fitur/simpan.dart';

/// Alarm dan notifikasi untuk tugas, pengingat harian, dan jadwal.
class Pengingat {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _siap = false;
  static const _idTes = 99999;

  static const suara = [
    ('Alarm HP', 'content://settings/system/alarm_alert'),
    ('Nada dering', 'content://settings/system/ringtone'),
    ('Nada notifikasi', 'content://settings/system/notification_sound'),
  ];

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  static Future<void> _mulai() async {
    if (_siap) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _siap = true;
  }

  static bool pakaiAlarm(SharedPreferences p) =>
      p.getBool('pakaiAlarm') ?? true;

  static int indeksSuara(SharedPreferences p) =>
      (p.getInt('suaraAlarm') ?? 0).clamp(0, suara.length - 1);

  static NotificationDetails _rincian(SharedPreferences p) {
    if (!pakaiAlarm(p)) {
      return const NotificationDetails(
        android: AndroidNotificationDetails(
          'tugas',
          'Pengingat',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
    }
    final i = indeksSuara(p);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'alarm_$i',
        'Alarm (${suara[i].$1})',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        sound: UriAndroidNotificationSound(suara[i].$2),
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 800, 600, 800]),
        // 4 = bunyi diulang terus sampai notifikasi dimatikan
        additionalFlags: Int32List.fromList([4]),
        actions: const [
          AndroidNotificationAction('matikan', 'Matikan',
              cancelNotification: true),
        ],
      ),
    );
  }

  static DateTime? waktu(Map<String, dynamic> t) {
    final d = t['d'] as String?;
    if (d == null) return null;
    return DateTime.tryParse('$d ${t['j'] ?? '08:00'}:00');
  }

  /// Jam mulai dari tulisan bebas, misalnya "07.30-09.00".
  static (int, int)? jamMulai(String teks) {
    final m = RegExp(r'(\d{1,2})[.:](\d{2})').firstMatch(teks);
    if (m == null) return null;
    final j = int.parse(m.group(1)!), n = int.parse(m.group(2)!);
    return j < 24 && n < 60 ? (j, n) : null;
  }

  static Future<void> mintaIzin() async {
    try {
      await _mulai();
      await _android?.requestNotificationsPermission();
      if (await _android?.canScheduleExactNotifications() == false) {
        await _android?.requestExactAlarmsPermission();
      }
    } catch (_) {
      // notifikasi tidak tersedia, data tetap tersimpan
    }
  }

  static Future<bool> tes(SharedPreferences p) async {
    try {
      await mintaIzin();
      await _plugin.show(
        id: _idTes,
        title: 'Tes alarm',
        body: 'Ketuk Matikan untuk berhenti',
        notificationDetails: _rincian(p),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> hentikanTes() async {
    try {
      await _plugin.cancel(id: _idTes);
    } catch (_) {}
  }

  static Future<void> _pasang(
    SharedPreferences p,
    int id,
    String judul,
    String isi,
    DateTime kapan, [
    DateTimeComponents? ulang,
  ]) async {
    Future<void> pakai(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id: id,
          title: judul,
          body: isi,
          scheduledDate: tz.TZDateTime.from(kapan, tz.local),
          notificationDetails: _rincian(p),
          androidScheduleMode: mode,
          matchDateTimeComponents: ulang,
        );
    try {
      await pakai(pakaiAlarm(p)
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.inexactAllowWhileIdle);
    } catch (_) {
      // izin alarm tepat waktu ditolak
      await pakai(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  /// Hapus semua jadwal lalu pasang ulang sesuai data.
  static Future<void> sinkron(SharedPreferences prefs) async {
    try {
      final data = bacaData(prefs, 'tugas');
      final rutin = bacaData(prefs, 'rutin');
      final jadwal = bacaData(prefs, 'jadwal');
      if (!_siap &&
          rutin.isEmpty &&
          data.every((t) => t['d'] == null) &&
          jadwal.every((j) => j['g'] != true)) {
        return;
      }
      await _mulai();
      await _plugin.cancelAll();
      final kini = DateTime.now();
      for (var i = 0; i < data.length; i++) {
        final kapan = waktu(data[i]);
        if (data[i]['s'] == true || kapan == null || !kapan.isAfter(kini)) {
          continue;
        }
        await _pasang(
            prefs, i, 'Pengingat tugas', data[i]['t'] as String, kapan);
      }
      for (var i = 0; i < rutin.length; i++) {
        if (rutin[i]['a'] != true) continue;
        final jam = (rutin[i]['j'] as String).split(':');
        var kapan = DateTime(kini.year, kini.month, kini.day,
            int.parse(jam[0]), int.parse(jam[1]));
        if (!kapan.isAfter(kini)) {
          kapan = kapan.add(const Duration(days: 1));
        }
        await _pasang(prefs, 10000 + i, 'Pengingat harian',
            rutin[i]['n'] as String, kapan, DateTimeComponents.time);
      }
      for (var i = 0; i < jadwal.length; i++) {
        final jam = jamMulai(jadwal[i]['j'] as String);
        if (jadwal[i]['g'] != true || jam == null) continue;
        final selisih = ((jadwal[i]['h'] as int) + 1 - kini.weekday) % 7;
        var kapan = DateTime(
            kini.year, kini.month, kini.day + selisih, jam.$1, jam.$2);
        if (!kapan.isAfter(kini)) {
          kapan = kapan.add(const Duration(days: 7));
        }
        await _pasang(prefs, 20000 + i, 'Jadwal', jadwal[i]['m'] as String,
            kapan, DateTimeComponents.dayOfWeekAndTime);
      }
    } catch (_) {
      // notifikasi tidak tersedia, data tetap tersimpan
    }
  }
}
