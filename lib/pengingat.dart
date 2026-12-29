import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'fitur/simpan.dart';

/// Pengingat notifikasi untuk tugas yang punya tenggat.
class Pengingat {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _siap = false;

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

  static DateTime? waktu(Map<String, dynamic> t) {
    final d = t['d'] as String?;
    if (d == null) return null;
    return DateTime.tryParse('$d ${t['j'] ?? '08:00'}:00');
  }

  static Future<void> mintaIzin() async {
    try {
      await _mulai();
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {
      // notifikasi tidak tersedia, tugas tetap tersimpan
    }
  }

  /// Hapus semua jadwal lalu pasang ulang sesuai daftar tugas.
  static Future<void> sinkron(SharedPreferences prefs) async {
    try {
      final data = bacaData(prefs, 'tugas');
      final rutin = bacaData(prefs, 'rutin');
      if (!_siap && rutin.isEmpty && data.every((t) => t['d'] == null)) return;
      await _mulai();
      await _plugin.cancelAll();
      for (var i = 0; i < data.length; i++) {
        final kapan = waktu(data[i]);
        if (data[i]['s'] == true ||
            kapan == null ||
            !kapan.isAfter(DateTime.now())) {
          continue;
        }
        await _plugin.zonedSchedule(
          id: i,
          title: 'Pengingat tugas',
          body: data[i]['t'] as String,
          scheduledDate: tz.TZDateTime.from(kapan, tz.local),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'tugas',
              'Pengingat tugas',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
      final kini = DateTime.now();
      for (var i = 0; i < rutin.length; i++) {
        if (rutin[i]['a'] != true) continue;
        final jam = (rutin[i]['j'] as String).split(':');
        var kapan = DateTime(kini.year, kini.month, kini.day,
            int.parse(jam[0]), int.parse(jam[1]));
        if (!kapan.isAfter(kini)) {
          kapan = kapan.add(const Duration(days: 1));
        }
        await _plugin.zonedSchedule(
          id: 10000 + i,
          title: 'Pengingat harian',
          body: rutin[i]['n'] as String,
          scheduledDate: tz.TZDateTime.from(kapan, tz.local),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'rutin',
              'Pengingat harian',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (_) {
      // notifikasi tidak tersedia, data tetap tersimpan
    }
  }
}
