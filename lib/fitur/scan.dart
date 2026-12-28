import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'pratinjau.dart';

class ScanDokumen extends StatefulWidget {
  const ScanDokumen({super.key});

  @override
  State<ScanDokumen> createState() => _ScanDokumenState();
}

class _ScanDokumenState extends State<ScanDokumen> {
  final halaman = <Uint8List>[];
  bool kartu = false;

  Future<void> ambil(ImageSource sumber) async {
    final file = await ImagePicker().pickImage(
      source: sumber,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 90,
    );
    if (file == null) return;
    final data = await file.readAsBytes();
    if (!mounted) return;
    final hasil = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(builder: (_) => _Potong(data: data)),
    );
    if (hasil != null && mounted) setState(() => halaman.add(hasil));
  }

  Future<Uint8List> susun() async {
    final doc = pw.Document();
    if (kartu) {
      // ukuran asli kartu: lebar 85,6 mm
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (_) => [
            for (final h in halaman)
              pw.Center(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 16),
                  child: pw.Image(pw.MemoryImage(h),
                      width: 85.6 * PdfPageFormat.mm),
                ),
              ),
          ],
        ),
      );
    } else {
      for (final h in halaman) {
        final gambar = pw.MemoryImage(h);
        doc.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(20),
            build: (_) => pw.Center(
              child: pw.Image(gambar, fit: pw.BoxFit.contain),
            ),
          ),
        );
      }
    }
    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Dokumen')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            onPressed: () => ambil(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_rounded),
            label: const Text('Foto dokumen'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => ambil(ImageSource.gallery),
            icon: const Icon(Icons.image_rounded),
            label: const Text('Dari galeri'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ukuran kartu (KTP)'),
            subtitle: const Text('Dicetak seukuran aslinya di kertas A4'),
            value: kartu,
            onChanged: (v) => setState(() => kartu = v),
          ),
          for (var i = 0; i < halaman.length; i++)
            Card(
              child: ListTile(
                leading: Image.memory(halaman[i],
                    width: 56, height: 56, fit: BoxFit.cover),
                title: Text('Halaman ${i + 1}'),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() => halaman.removeAt(i)),
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (halaman.isNotEmpty)
            FilledButton(
              onPressed: () => bukaPratinjau(context, 'scan.pdf', susun),
              child: const Text('Buat PDF'),
            ),
        ],
      ),
    );
  }
}

class _Potong extends StatefulWidget {
  const _Potong({required this.data});
  final Uint8List data;

  @override
  State<_Potong> createState() => _PotongState();
}

class _PotongState extends State<_Potong> {
  ui.Image? gambar;
  // batas potong dalam pecahan 0..1
  double kiri = .05, atas = .05, kanan = .95, bawah = .95;
  bool hitamPutih = false;
  bool memproses = false;

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    final codec = await ui.instantiateImageCodec(widget.data);
    final frame = await codec.getNextFrame();
    if (mounted) setState(() => gambar = frame.image);
  }

  static const _abu = ColorFilter.matrix(<double>[
    0.32, 1.07, 0.11, 0, -40, //
    0.32, 1.07, 0.11, 0, -40, //
    0.32, 1.07, 0.11, 0, -40, //
    0, 0, 0, 1, 0, //
  ]);

  Future<void> selesai() async {
    final g = gambar!;
    setState(() => memproses = true);
    final asal = Rect.fromLTRB(
      kiri * g.width,
      atas * g.height,
      kanan * g.width,
      bawah * g.height,
    );
    final lebar = max(1, asal.width.round());
    final tinggi = max(1, asal.height.round());
    final perekam = ui.PictureRecorder();
    final cat = Paint()..filterQuality = FilterQuality.high;
    if (hitamPutih) cat.colorFilter = _abu;
    Canvas(perekam).drawImageRect(
      g,
      asal,
      Rect.fromLTWH(0, 0, lebar.toDouble(), tinggi.toDouble()),
      cat,
    );
    final hasil = await perekam.endRecording().toImage(lebar, tinggi);
    final bytes = await hasil.toByteData(format: ui.ImageByteFormat.png);
    if (mounted && bytes != null) {
      Navigator.pop(context, bytes.buffer.asUint8List());
    }
  }

  void geser(bool ujungKiri, bool ujungAtas, Offset d, Size s) {
    setState(() {
      final dx = d.dx / s.width;
      final dy = d.dy / s.height;
      if (ujungKiri) {
        kiri = max(0.0, min(kiri + dx, kanan - .1));
      } else {
        kanan = min(1.0, max(kanan + dx, kiri + .1));
      }
      if (ujungAtas) {
        atas = max(0.0, min(atas + dy, bawah - .1));
      } else {
        bawah = min(1.0, max(bawah + dy, atas + .1));
      }
    });
  }

  Widget pegangan(bool ujungKiri, bool ujungAtas, Size s) {
    return Positioned(
      left: (ujungKiri ? kiri : kanan) * s.width - 22,
      top: (ujungAtas ? atas : bawah) * s.height - 22,
      child: GestureDetector(
        onPanUpdate: (d) => geser(ujungKiri, ujungAtas, d.delta, s),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          color: Colors.transparent,
          child: const CircleAvatar(radius: 11, backgroundColor: Colors.amber),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = gambar;
    return Scaffold(
      appBar: AppBar(title: const Text('Potong')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: g == null
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: g.width / g.height,
                          child: LayoutBuilder(
                            builder: (_, batas) {
                              final s = batas.biggest;
                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned.fill(
                                    child: RawImage(
                                        image: g, fit: BoxFit.fill),
                                  ),
                                  Positioned(
                                    left: kiri * s.width,
                                    top: atas * s.height,
                                    width: (kanan - kiri) * s.width,
                                    height: (bawah - atas) * s.height,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.amber, width: 2),
                                      ),
                                    ),
                                  ),
                                  pegangan(true, true, s),
                                  pegangan(false, true, s),
                                  pegangan(true, false, s),
                                  pegangan(false, false, s),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
            ),
            SwitchListTile(
              title: const Text('Hitam putih (seperti fotokopi)'),
              value: hitamPutih,
              onChanged: (v) => setState(() => hitamPutih = v),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: g == null || memproses ? null : selesai,
                child: Text(memproses ? 'Memproses...' : 'Pakai'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
