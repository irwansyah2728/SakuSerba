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

  Widget lencana(String teks, bool baru) {
    final skema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: baru ? skema.primary : skema.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: baru ? skema.onPrimary : skema.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget kepala() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF23B5FF), Color(0xFF1537EB)],
        ),
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, nilai, anak) =>
                Transform.scale(scale: nilai, child: anak),
            child: const CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white,
              child: Icon(Icons.rocket_launch_rounded,
                  size: 34, color: Color(0xFF1537EB)),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Update tersedia!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget progres() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: berkas != null ? 1 : persen),
      duration: const Duration(milliseconds: 250),
      builder: (_, nilai, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${(nilai * 100).round()}%',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: nilai,
            minHeight: 12,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          Text(
            berkas != null ? 'Unduhan selesai' : 'Sedang mengunduh...',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = widget.catatan
        .split('\n')
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty && !b.endsWith(':'))
        .map((b) => b.startsWith('- ') ? b.substring(2) : b)
        .toList();
    return PopScope(
      canPop: false,
      child: Dialog(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              kepala(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        lencana('v${widget.lama}', false),
                        const Icon(Icons.arrow_forward_rounded),
                        lencana('v${widget.baru}', true),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (daftar.isNotEmpty) ...[
                      const Text('Yang baru',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      for (final baris in daftar)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_circle_rounded,
                                  size: 20, color: Color(0xFF1C76F5)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(baris)),
                            ],
                          ),
                        ),
                    ],
                    if (mengunduh || berkas != null) ...[
                      const SizedBox(height: 14),
                      progres(),
                    ],
                    if (pesan != null) ...[
                      const SizedBox(height: 12),
                      Text(pesan!, textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 18),
                    if (!mengunduh)
                      FilledButton.icon(
                        onPressed: berkas == null ? unduh : pasang,
                        icon: Icon(berkas == null
                            ? Icons.download_rounded
                            : Icons.install_mobile_rounded),
                        label: Text(berkas == null
                            ? 'Update sekarang'
                            : 'Pasang sekarang'),
                      ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(mengunduh ? 'Batal' : 'Nanti saja'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
