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

const daftarLogo = ['brand', '🚀', '🔥', '⚡', '🐱', '🎮', '🌙', '👑'];

const menuAwal = [
  'sertifikat',
  'catatan',
  'spin',
  'patungan',
  'skor',
  'tod',
  'keuangan',
  'tugas',
  'habit',
  'qr',
  'fotopdf',
];

class Setelan extends ChangeNotifier {
  Setelan(this.prefs);
  final SharedPreferences prefs;

  String get nama => prefs.getString('nama') ?? 'SakuSerba';
  String get logo => prefs.getString('logo') ?? daftarLogo.first;
  bool get gelap => prefs.getBool('gelap') ?? false;
  int get indeksWarna =>
      (prefs.getInt('warna') ?? 0).clamp(0, daftarWarna.length - 1);
  Color get warna => daftarWarna[indeksWarna];

  List<String> get urutan {
    final simpan = prefs.getStringList('urutan') ?? [];
    return [
      ...simpan.where(menuAwal.contains),
      ...menuAwal.where((m) => !simpan.contains(m)),
    ];
  }

  Future<void> ubahNama(String v) async {
    await prefs.setString('nama', v);
    notifyListeners();
  }

  Future<void> ubahLogo(String v) async {
    await prefs.setString('logo', v);
    notifyListeners();
  }

  Future<void> ubahGelap(bool v) async {
    await prefs.setBool('gelap', v);
    notifyListeners();
  }

  Future<void> ubahWarna(int v) async {
    await prefs.setInt('warna', v);
    notifyListeners();
  }

  void pindahMenu(int lama, int baru) {
    final list = urutan;
    if (baru > lama) baru--;
    list.insert(baru, list.removeAt(lama));
    prefs.setStringList('urutan', list);
    notifyListeners();
  }
}
