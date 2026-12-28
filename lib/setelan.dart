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
  'sertifikat',
  'catatan',
  'spin',
  'patungan',
  'keuangan',
  'tugas',
  'habit',
  'qr',
  'fotopdf',
];

class Setelan extends ChangeNotifier {
  Setelan(this.prefs);
  final SharedPreferences prefs;

  String get nama => 'SakuSerba';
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
