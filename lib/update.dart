import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const _rilis =
    'https://api.github.com/repos/irwansyah2728/SakuSerba/releases/latest';

bool lebihBaru(String a, String b) {
  List<int> angka(String v) =>
      v.split('.').map((s) => int.tryParse(s) ?? 0).toList();
  final x = angka(a), y = angka(b);
  for (var i = 0; i < 3; i++) {
    final m = i < x.length ? x[i] : 0;
    final n = i < y.length ? y[i] : 0;
    if (m != n) return m > n;
  }
  return false;
}

Future<void> cekUpdate(BuildContext context) async {
  try {
    final res = await http
        .get(Uri.parse(_rilis))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return;
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final baru = (data['tag_name'] as String).replaceFirst('v', '');
    final info = await PackageInfo.fromPlatform();
    if (!lebihBaru(baru, info.version) || !context.mounted) return;
    final url = (data['assets'] as List).first['browser_download_url'] as String;
    final catatan = (data['body'] as String? ?? '').trim();
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Update $baru tersedia'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Versi terpasang: ${info.version}'),
              Text('Versi terbaru: $baru',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              if (catatan.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(catatan),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Nanti'),
          ),
          TextButton(
            onPressed: () => launchUrl(
              Uri.parse(url),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text('Unduh'),
          ),
        ],
      ),
    );
  } catch (_) {
    // offline atau belum ada rilis: lewati
  }
}
