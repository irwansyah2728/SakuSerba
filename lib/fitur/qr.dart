import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide Barcode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class KodeQr extends StatefulWidget {
  const KodeQr({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<KodeQr> createState() => _KodeQrState();
}

/// Tanda khusus di QR WiFi harus diberi garis miring.
String _aman(String s) =>
    s.replaceAllMapped(RegExp(r'[\\;,:"]'), (m) => '\\${m[0]}');

class _KodeQrState extends State<KodeQr> {
  int jenis = 0;
  String teks = '';
  String ssid = '', sandi = '';
  String nama = '', telepon = '', email = '';
  String? hasil;
  late List<String> riwayat =
      widget.prefs.getStringList('qrRiwayat') ?? [];

  String get isi => switch (jenis) {
        1 => ssid.isEmpty
            ? ''
            : sandi.isEmpty
                ? 'WIFI:T:nopass;S:${_aman(ssid)};;'
                : 'WIFI:T:WPA;S:${_aman(ssid)};P:${_aman(sandi)};;',
        2 => nama.isEmpty || telepon.isEmpty
            ? ''
            : 'BEGIN:VCARD\nVERSION:3.0\nN:$nama\nFN:$nama\nTEL:$telepon\n'
                '${email.isEmpty ? '' : 'EMAIL:$email\n'}END:VCARD',
        _ => teks,
      };

  void simpanRiwayat() => widget.prefs.setStringList('qrRiwayat', riwayat);

  Future<void> scan() async {
    final data = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _Pemindai()),
    );
    if (data == null || !mounted) return;
    setState(() {
      hasil = data;
      riwayat = [data, ...riwayat.where((r) => r != data)].take(30).toList();
    });
    simpanRiwayat();
  }

  Widget baris(String data, {VoidCallback? hapus}) => Card(
        child: ListTile(
          title: SelectableText(data),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (data.startsWith('http'))
                IconButton(
                  tooltip: 'Buka',
                  icon: const Icon(Icons.open_in_new_rounded),
                  onPressed: () {
                    final alamat = Uri.tryParse(data);
                    if (alamat != null) {
                      launchUrl(alamat, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              IconButton(
                tooltip: 'Salin',
                icon: const Icon(Icons.copy_rounded),
                onPressed: () => Clipboard.setData(ClipboardData(text: data)),
              ),
              if (hapus != null)
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: hapus,
                ),
            ],
          ),
        ),
      );

  Widget kolom(String kunci, String label, ValueChanged<String> ubah,
          {TextInputType? tipe}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          key: ValueKey(kunci),
          keyboardType: tipe,
          decoration: InputDecoration(labelText: label),
          onChanged: (v) => setState(() => ubah(v.trim())),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final data = isi;
    return Scaffold(
      appBar: AppBar(title: const Text('Kode QR')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            onPressed: scan,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: const Text('Scan kode'),
          ),
          if (hasil != null) baris(hasil!),
          const SizedBox(height: 24),
          const Text('Buat QR'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final (i, j) in const ['Teks / link', 'WiFi', 'Kontak'].indexed)
                ChoiceChip(
                  label: Text(j),
                  selected: jenis == i,
                  onSelected: (_) => setState(() {
                    jenis = i;
                    teks = ssid = sandi = nama = telepon = email = '';
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (jenis == 0)
            kolom('teks', 'Teks atau link', (v) => teks = v),
          if (jenis == 1) ...[
            kolom('ssid', 'Nama WiFi', (v) => ssid = v),
            kolom('sandi', 'Kata sandi WiFi', (v) => sandi = v),
          ],
          if (jenis == 2) ...[
            kolom('nama', 'Nama', (v) => nama = v),
            kolom('telepon', 'Nomor HP', (v) => telepon = v,
                tipe: TextInputType.phone),
            kolom('email', 'Email (boleh kosong)', (v) => email = v,
                tipe: TextInputType.emailAddress),
          ],
          if (data.isNotEmpty && data.length <= 600)
            Center(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: CustomPaint(
                  size: const Size.square(220),
                  painter: _Qr(data),
                ),
              ),
            ),
          if (data.length > 600) const Text('Teks terlalu panjang untuk QR'),
          if (riwayat.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('Riwayat scan'),
            for (final r in riwayat)
              baris(r, hapus: () {
                setState(() => riwayat.remove(r));
                simpanRiwayat();
              }),
          ],
        ],
      ),
    );
  }
}

class _Qr extends CustomPainter {
  _Qr(this.data);
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()..color = Colors.black;
    final elemen = Barcode.qrCode()
        .make(data, width: size.width, height: size.height);
    for (final e in elemen) {
      if (e is BarcodeBar && e.black) {
        canvas.drawRect(
            Rect.fromLTWH(e.left, e.top, e.width, e.height), kuas);
      }
    }
  }

  @override
  bool shouldRepaint(_Qr lama) => lama.data != data;
}

class _Pemindai extends StatefulWidget {
  const _Pemindai();

  @override
  State<_Pemindai> createState() => _PemindaiState();
}

class _PemindaiState extends State<_Pemindai> {
  bool selesai = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Arahkan ke kode')),
      body: MobileScanner(
        onDetect: (tangkapan) {
          if (selesai) return;
          for (final kode in tangkapan.barcodes) {
            final teks = kode.rawValue;
            if (teks != null) {
              selesai = true;
              Navigator.pop(context, teks);
              return;
            }
          }
        },
      ),
    );
  }
}
