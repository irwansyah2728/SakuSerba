import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Halaman tanda tangan. Mengembalikan gambar PNG.
class TandaTangan extends StatefulWidget {
  const TandaTangan({super.key});

  @override
  State<TandaTangan> createState() => _TandaTanganState();
}

class _TandaTanganState extends State<TandaTangan> {
  static const ukuran = Size(320, 180);
  final garis = <List<Offset>>[];

  Future<void> simpan() async {
    if (garis.isEmpty) return;
    final rekam = ui.PictureRecorder();
    final canvas = Canvas(rekam)..scale(2);
    _Coretan(garis).paint(canvas, ukuran);
    final gambar = await rekam.endRecording().toImage(640, 360);
    final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
    gambar.dispose();
    if (!mounted || data == null) return;
    Navigator.pop<Uint8List>(context, data.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tanda Tangan')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('Tanda tangan di kotak putih'),
                const SizedBox(height: 12),
                FittedBox(
                  child: Container(
                    color: Colors.white,
                    width: ukuran.width,
                    height: ukuran.height,
                    child: GestureDetector(
                      onPanStart: (d) =>
                          setState(() => garis.add([d.localPosition])),
                      onPanUpdate: (d) =>
                          setState(() => garis.last.add(d.localPosition)),
                      child: ClipRect(
                        child: CustomPaint(
                          size: ukuran,
                          painter: _Coretan(garis),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(onPressed: simpan, child: const Text('Pakai')),
                TextButton(
                  onPressed: () => setState(garis.clear),
                  child: const Text('Hapus'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Coretan extends CustomPainter {
  _Coretan(this.garis);
  final List<List<Offset>> garis;

  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()
      ..color = Colors.black
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final g in garis) {
      final jalur = Path()..moveTo(g.first.dx, g.first.dy);
      for (final p in g) {
        jalur.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(jalur, kuas);
    }
  }

  @override
  bool shouldRepaint(_Coretan lama) => true;
}
