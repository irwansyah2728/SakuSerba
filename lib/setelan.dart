import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'tema.dart';

const daftarWarna = [
  royal,
  Colors.teal,
  Colors.green,
  Colors.orange,
  Colors.red,
  Colors.pink,
  Colors.purple,
];

const menuAwal = [
  'ai',
  'sertifikat',
  'catatan',
  'spin',
  'patungan',
  'keuangan',
  'tugas',
  'habit',
  'qr',
  'fotopdf',
  'nota',
  'surat',
  'scan',
  'utang',
  'suara',
  'makalah',
  'cv',
  'kartu',
  'absensi',
  'kalkulator',
  'jadwal',
  'belanja',
  'rutin',
  'proposal',
  'pkl',
  'notulen',
  'kwitansi',
  'riwayat',
];

class Setelan extends ChangeNotifier {
  Setelan(this.prefs);
  final SharedPreferences prefs;

  String get nama => 'SakuSerba';
  bool get gelap => prefs.getBool('gelap') ?? true;
  int get indeksWarna =>
      (prefs.getInt('warna') ?? 0).clamp(0, daftarWarna.length - 1);
  Color get warna => daftarWarna[indeksWarna];

  List<String> get urutan => menuAwal;

  static const batasFavorit = 6;

  List<String> get favorit => [
        for (final id in prefs.getStringList('favorit') ?? <String>[])
          if (menuAwal.contains(id)) id,
      ];

  /// Mengembalikan false kalau bintang sudah penuh.
  Future<bool> ubahFavorit(String id) async {
    final f = favorit;
    if (!f.remove(id)) {
      if (f.length >= batasFavorit) return false;
      f.add(id);
    }
    await prefs.setStringList('favorit', f);
    notifyListeners();
    return true;
  }

  /// Dipakai setelah data dipulihkan dari backup.
  void muatUlang() => notifyListeners();

  Future<void> ubahGelap(bool v) async {
    await prefs.setBool('gelap', v);
    notifyListeners();
  }

  Future<void> ubahWarna(int v) async {
    await prefs.setInt('warna', v);
    notifyListeners();
  }
}
