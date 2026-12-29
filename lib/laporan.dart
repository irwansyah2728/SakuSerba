import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'layanan_ai.dart';

/// Menangkap error aplikasi dan mengirimnya ke server pembuat.
/// Yang dikirim hanya pesan error, urutan kode, versi, dan waktu.
class Laporan {
  static const pilihan = ['Selalu kirim', 'Tanya dulu', 'Jangan kirim'];
  static SharedPreferences? _prefs;
  static bool _mengirim = false;

  static int mode(SharedPreferences p) =>
      (p.getInt('lapor') ?? 1).clamp(0, 2);

  static void pasang(SharedPreferences p) {
    _prefs = p;
    final lama = FlutterError.onError;
    FlutterError.onError = (d) {
      lama?.call(d);
      // tampilan yang kepanjangan bukan crash
      if (!d.silent && d.library != 'rendering library') {
        _catat(d.exception, d.stack);
      }
    };
    PlatformDispatcher.instance.onError = (e, s) {
      debugPrint('$e\n$s');
      _catat(e, s);
      return true;
    };
  }

  static String _potong(String s, int n) =>
      s.length <= n ? s : s.substring(0, n);

  static void _catat(Object e, StackTrace? s) {
    final p = _prefs;
    if (p == null || mode(p) == 2) return;
    p.setString(
      'crashTunda',
      jsonEncode({
        'galat': _potong('$e', 500),
        'jejak': _potong('${s ?? ''}', 2500),
        'waktu': DateTime.now().toIso8601String(),
      }),
    ).then((_) {
      if (mode(p) == 0) kirim(p);
    });
  }

  static Future<bool> kirim(SharedPreferences p) async {
    final data = p.getString('crashTunda');
    if (data == null || _mengirim) return false;
    _mengirim = true;
    try {
      final info = await PackageInfo.fromPlatform();
      final r = await http
          .post(
            Uri.parse('$serverAi/crash'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              ...jsonDecode(data) as Map<String, dynamic>,
              'versi': info.version,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return false;
      await p.remove('crashTunda');
      return true;
    } catch (_) {
      return false;
    } finally {
      _mengirim = false;
    }
  }

  /// Dipanggil saat aplikasi dibuka, untuk laporan yang belum terkirim.
  static Future<void> periksa(BuildContext context, SharedPreferences p) async {
    if (p.getString('crashTunda') == null || mode(p) == 2) return;
    if (mode(p) == 0) {
      kirim(p);
      return;
    }
    final ya = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Kirim laporan error?'),
        content: const Text(
            'Tadi ada error. Laporannya berisi pesan error dan versi '
            'aplikasi, untuk membantu pembuat memperbaiki.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    if (ya == true) {
      await kirim(p);
    } else {
      await p.remove('crashTunda');
    }
  }
}
