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
