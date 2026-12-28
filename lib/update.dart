import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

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

Future<String?> versiTerbaru() async {
  try {
    final res = await http
        .get(Uri.parse(_rilis))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['tag_name'] as String).replaceFirst('v', '');
  } catch (_) {
    return null;
  }
}

Future<void> cekUpdate(BuildContext context, {bool manual = false}) async {
  final pesan = ScaffoldMessenger.maybeOf(context);
  void kabari(String teks) {
    if (manual) pesan?.showSnackBar(SnackBar(content: Text(teks)));
  }

  try {
    final res = await http
        .get(Uri.parse(_rilis))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      kabari('Belum bisa cek update. Coba lagi nanti.');
      return;
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final baru = (data['tag_name'] as String).replaceFirst('v', '');
    final info = await PackageInfo.fromPlatform();
    if (!context.mounted) return;
    if (!lebihBaru(baru, info.version)) {
      kabari('Sudah versi terbaru.');
      return;
    }
    final apk = (data['assets'] as List).firstWhere(
        (a) => (a['name'] as String).endsWith('.apk'));
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogUpdate(
        lama: info.version,
        baru: baru,
        catatan: (data['body'] as String? ?? '').trim(),
        url: apk['browser_download_url'] as String,
      ),
    );
  } catch (_) {
    kabari('Gagal cek update. Periksa internet.');
  }
}

class _DialogUpdate extends StatefulWidget {
  const _DialogUpdate({
    required this.lama,
    required this.baru,
    required this.catatan,
    required this.url,
  });
  final String lama;
  final String baru;
  final String catatan;
  final String url;

  @override
  State<_DialogUpdate> createState() => _DialogUpdateState();
}

class _DialogUpdateState extends State<_DialogUpdate> {
  http.Client? klien;
  double persen = 0;
  bool mengunduh = false;
  String? berkas;
  String? pesan;

  @override
  void dispose() {
    klien?.close();
    super.dispose();
  }

  Future<void> unduh() async {
    setState(() {
      mengunduh = true;
      persen = 0;
      pesan = null;
    });
    IOSink? tulis;
    try {
      final c = klien = http.Client();
      final res = await c.send(http.Request('GET', Uri.parse(widget.url)));
      if (res.statusCode != 200) throw const HttpException('gagal');
      final folder = await getTemporaryDirectory();
      final file = File('${folder.path}/SakuSerba-v${widget.baru}.apk');
      final keluaran = tulis = file.openWrite();
      final total = res.contentLength ?? 0;
      var masuk = 0;
      await for (final potong in res.stream) {
        keluaran.add(potong);
        masuk += potong.length;
        if (mounted && total > 0) setState(() => persen = masuk / total);
      }
      await keluaran.close();
      tulis = null;
      if (total > 0 && masuk != total) throw const HttpException('terputus');
      if (!mounted) return;
      setState(() {
        berkas = file.path;
        mengunduh = false;
      });
      await pasang();
    } catch (_) {
      await tulis?.close();
      if (mounted) {
        setState(() {
          mengunduh = false;
          pesan = 'Unduhan gagal. Cek internet, lalu coba lagi.';
        });
      }
    }
  }

  Future<void> pasang() async {
    final hasil = await OpenFilex.open(
      berkas!,
      type: 'application/vnd.android.package-archive',
    );
    if (mounted && hasil.type != ResultType.done) {
      setState(() => pesan =
          'Aktifkan "Izinkan dari sumber ini", lalu ketuk Pasang lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text('Update ${widget.baru} tersedia'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Versi terpasang: ${widget.lama}'),
              Text('Versi terbaru: ${widget.baru}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text(widget.catatan),
              if (mengunduh || berkas != null) ...[
                const SizedBox(height: 16),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: berkas != null ? 1 : persen),
                  duration: const Duration(milliseconds: 250),
                  builder: (_, nilai, __) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LinearProgressIndicator(
                        value: nilai,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 6),
                      Text('${(nilai * 100).round()}%',
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ],
              if (pesan != null) ...[
                const SizedBox(height: 12),
                Text(pesan!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(mengunduh ? 'Batal' : 'Nanti'),
          ),
          if (!mengunduh)
            TextButton(
              onPressed: berkas == null ? unduh : pasang,
              child: Text(berkas == null ? 'Update' : 'Pasang'),
            ),
        ],
      ),
    );
  }
}
