import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide Barcode;

class KodeQr extends StatefulWidget {
  const KodeQr({super.key});

  @override
  State<KodeQr> createState() => _KodeQrState();
}

class _KodeQrState extends State<KodeQr> {
  String isi = '';
  String? hasil;

  Future<void> scan() async {
    final data = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _Pemindai()),
    );
    if (data != null && mounted) setState(() => hasil = data);
  }

  @override
  Widget build(BuildContext context) {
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
          if (hasil != null)
            Card(
              child: ListTile(
                title: SelectableText(hasil!),
                trailing: IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: hasil!)),
                ),
              ),
            ),
          const SizedBox(height: 24),
          TextField(
            maxLength: 300,
            decoration:
                const InputDecoration(labelText: 'Teks atau link untuk QR'),
            onChanged: (v) => setState(() => isi = v),
          ),
          if (isi.isNotEmpty)
            Center(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: CustomPaint(
                  size: const Size.square(220),
                  painter: _Qr(isi),
                ),
              ),
            ),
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
