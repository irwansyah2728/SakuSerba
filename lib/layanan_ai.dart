import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const serverAi = 'https://sakuserba-ai.muhziad280316.workers.dev';

/// Penanda acak per HP, dipakai server untuk batas harian.
String idAi(SharedPreferences prefs) {
  var id = prefs.getString('idAi');
  if (id == null) {
    final acak = Random.secure();
    id = List.generate(24, (_) => acak.nextInt(36).toRadixString(36)).join();
    prefs.setString('idAi', id);
  }
  return id;
}

/// Satu pertanyaan tanpa riwayat. Melempar [String] berisi pesan kalau gagal.
Future<String> tanyaAi(SharedPreferences prefs, String pertanyaan) async {
  final Map<String, dynamic> data;
  final int kode;
  try {
    final r = await http
        .post(
          Uri.parse(serverAi),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'id': idAi(prefs),
            'pesan': [
              {'role': 'user', 'content': pertanyaan},
            ],
          }),
        )
        .timeout(const Duration(seconds: 60));
    kode = r.statusCode;
    data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
  } catch (_) {
    throw 'Gagal terhubung. Cek internet kamu.';
  }
  final jawab = data['jawab'];
  if (kode == 200 && jawab is String) return jawab;
  throw '${data['error'] ?? 'AI gagal menjawab.'}';
}
