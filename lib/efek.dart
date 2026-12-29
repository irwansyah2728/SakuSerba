import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Muncul pelan dari bawah, bergiliran sesuai urutan.
class Muncul extends StatelessWidget {
  const Muncul({super.key, required this.urutan, required this.child});
  final int urutan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final giliran = min(urutan, 8);
    final lama = 280 + giliran * 60;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: lama),
      curve: Interval(giliran * 60 / lama, 1, curve: Curves.easeOutCubic),
      builder: (_, v, anak) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: anak),
      ),
      child: child,
    );
  }
}

/// Mengecil sedikit dan bergetar halus saat ditekan.
class Tekan extends StatefulWidget {
  const Tekan({super.key, required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  State<Tekan> createState() => _TekanState();
}

class _TekanState extends State<Tekan> {
  bool ditekan = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: ditekan ? 0.95 : 1,
      duration: const Duration(milliseconds: 110),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onHighlightChanged: (v) => setState(() => ditekan = v),
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onTap();
        },
        child: widget.child,
      ),
    );
  }
}

void _lapisan(BuildContext context, Widget Function(VoidCallback) isi) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entri;
  entri = OverlayEntry(
    builder: (_) => IgnorePointer(child: isi(() => entri.remove())),
  );
  overlay.insert(entri);
}

/// Centang beranimasi setelah menyimpan.
void centang(BuildContext context) {
  HapticFeedback.mediumImpact();
  _lapisan(
    context,
    (selesai) => Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        onEnd: selesai,
        builder: (_, v, __) => Opacity(
          opacity: v < 0.75 ? 1 : (1 - v) * 4,
          child: Transform.scale(
            scale: Curves.elasticOut.transform(min(1.0, v * 1.4)),
            child: const CircleAvatar(
              radius: 46,
              backgroundColor: Color(0xFF1FAA59),
              child: Icon(Icons.check_rounded, size: 58, color: Colors.white),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Hujan confetti sekali jalan.
void rayakan(BuildContext context) {
  HapticFeedback.mediumImpact();
  _lapisan(
    context,
    (selesai) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 2200),
      onEnd: selesai,
      builder: (_, v, __) =>
          CustomPaint(size: Size.infinite, painter: _Confetti(v)),
    ),
  );
}

class _Confetti extends CustomPainter {
  _Confetti(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    final acak = Random(7);
    for (var i = 0; i < 110; i++) {
      final x = acak.nextDouble() * size.width + sin(v * 9 + i) * 18;
      final mulai = -acak.nextDouble() * size.height * 0.6;
      final y = mulai + v * size.height * (1 + acak.nextDouble() * 0.8);
      final warna = Colors.primaries[i % Colors.primaries.length]
          .withValues(alpha: v < 0.8 ? 1 : (1 - v) * 5);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(v * 8 + i);
      canvas.drawRect(const Rect.fromLTWH(-4, -6, 8, 12), Paint()..color = warna);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Confetti lama) => lama.v != v;
}

/// Pesan "Dihapus" dengan tombol Urungkan.
void tawarkanUrung(BuildContext context, VoidCallback kembalikan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: const Text('Dihapus'),
      persist: false,
      duration: const Duration(seconds: 5),
      action: SnackBarAction(label: 'Urungkan', onPressed: kembalikan),
    ));
}

/// Kotak ubah data. Mengembalikan isian baru, atau null kalau batal.
Future<List<String>?> ubahIsian(
  BuildContext context,
  String judul,
  List<(String, String)> isian,
) {
  final nilai = [for (final i in isian) i.$2];
  return showDialog<List<String>>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(judul),
      content: SingleChildScrollView(
        child: Column(
          children: [
            for (var i = 0; i < isian.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  initialValue: nilai[i],
                  minLines: 1,
                  maxLines: 6,
                  onChanged: (v) => nilai[i] = v,
                  decoration: InputDecoration(labelText: isian[i].$1),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialog, nilai),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}
