import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

List<Map<String, dynamic>> bacaData(SharedPreferences p, String kunci) => [
      for (final s in p.getStringList(kunci) ?? <String>[])
        jsonDecode(s) as Map<String, dynamic>,
    ];

void tulisData(
    SharedPreferences p, String kunci, List<Map<String, dynamic>> data) {
  p.setStringList(kunci, [for (final d in data) jsonEncode(d)]);
}

String hari(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime mundur(int n) {
  final s = DateTime.now();
  return DateTime(s.year, s.month, s.day - n);
}

String rupiah(int n) {
  final angka = n.abs().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  return '${n < 0 ? '-' : ''}Rp $angka';
}
