import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'efek.dart';
import 'fitur/pratinjau.dart';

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

/// Benar kalau ada versi lebih baru, dipakai untuk titik merah.
final adaUpdate = ValueNotifier<bool>(false);

Future<void> cekUpdate(BuildContext context,
    {bool manual = false, SharedPreferences? prefs}) async {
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
      adaUpdate.value = false;
      kabari('Sudah versi terbaru.');
      return;
    }
    adaUpdate.value = true;
    final apk = (data['assets'] as List)
        .firstWhere((a) => (a['name'] as String).endsWith('.apk'));
    final catatan = (data['body'] as String? ?? '').trim();
    await prefs?.setString('catatanBaru', catatan);
    if (!context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _HalamanUpdate(
          lama: info.version,
          baru: baru,
          catatan: catatan,
          url: apk['browser_download_url'] as String,
          ukuran: apk['size'] as int? ?? 0,
          tanggal: DateTime.tryParse(data['published_at'] as String? ?? ''),
        ),
      ),
    );
  } catch (_) {
    kabari('Gagal cek update. Periksa internet.');
  }
}

List<String> _barisCatatan(String catatan) => catatan
    .split('\n')
    .map((b) => b.trim())
    .where((b) => b.isNotEmpty && !b.endsWith(':'))
    .map((b) => b.startsWith('- ') ? b.substring(2) : b)
    .toList();

List<Widget> _daftarCatatan(String catatan) => [
      for (final baris in _barisCatatan(catatan))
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
    ];

/// Ditampilkan sekali saat aplikasi pertama dibuka setelah update.
Future<void> cekSelesaiUpdate(
    BuildContext context, SharedPreferences prefs) async {
  try {
    final info = await PackageInfo.fromPlatform();
    final dilihat = prefs.getString('versiDilihat');
    // pemasangan baru belum punya data apa pun
    final penggunaLama = prefs.getKeys().any((k) => k != 'backupTerakhir');
    await prefs.setString('versiDilihat', info.version);
    if (dilihat == info.version || !penggunaLama || !context.mounted) return;
    final catatan = prefs.getString('catatanBaru') ?? '';
    final tutup = Navigator.push(
      context,
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (layar) => Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 40),
                const CircleAvatar(
                  radius: 52,
                  backgroundColor: Color(0xFF1FAA59),
                  child: Icon(Icons.check_rounded,
                      size: 66, color: Colors.white),
                ),
                const SizedBox(height: 20),
                Text(
                  'Berhasil diupdate!\nSakuSerba v${info.version}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 24),
                ..._daftarCatatan(catatan),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(layar),
                  child: const Text('Mulai pakai'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    rayakan(context);
    await tutup;
  } catch (_) {
    // info versi tidak tersedia
  }
}

class _HalamanUpdate extends StatefulWidget {
  const _HalamanUpdate({
    required this.lama,
    required this.baru,
    required this.catatan,
    required this.url,
    required this.ukuran,
    required this.tanggal,
  });
  final String lama;
  final String baru;
  final String catatan;
  final String url;
  final int ukuran;
  final DateTime? tanggal;

  @override
  State<_HalamanUpdate> createState() => _HalamanUpdateState();
}

class _HalamanUpdateState extends State<_HalamanUpdate> {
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

  String mb(num byte) => '${(byte / 1048576).toStringAsFixed(1)} MB';

  Widget lingkaran() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: berkas != null ? 1 : persen),
      duration: const Duration(milliseconds: 250),
      builder: (context, nilai, _) => SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: nilai,
                strokeWidth: 14,
                strokeCap: StrokeCap.round,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
            Align(
              alignment: Alignment(0, 0.15 - 0.65 * nilai),
              child: Icon(Icons.rocket_launch_rounded,
                  size: 56, color: Theme.of(context).colorScheme.primary),
            ),
            Align(
              alignment: const Alignment(0, 0.55),
              child: Text(
                '${(nilai * 100).round()}%',
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tanggal = widget.tanggal?.toLocal();
    final total = widget.ukuran;
    final sisa = berkas != null ? 0 : total * (1 - persen);
    final skema = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [skema.primary.withValues(alpha: 0.35), skema.surface],
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Update tersedia!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text('v${widget.lama}  →  v${widget.baru}',
                    textAlign: TextAlign.center),
                const SizedBox(height: 24),
                Center(child: lingkaran()),
                const SizedBox(height: 16),
                Text(
                  [
                    if (total > 0) 'Ukuran ${mb(total)}',
                    if (mengunduh && total > 0) 'sisa ${mb(sisa)}',
                    if (tanggal != null) 'rilis ${tanggalPanjang(tanggal)}',
                  ].join('  •  '),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (_barisCatatan(widget.catatan).isNotEmpty) ...[
                  const Text('Yang baru',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  ..._daftarCatatan(widget.catatan),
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
        ),
      ),
    );
  }
}
