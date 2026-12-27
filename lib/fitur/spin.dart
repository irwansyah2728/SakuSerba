import 'dart:math';
import 'package:flutter/material.dart';
import '../tema.dart';

class SpinMakan extends StatefulWidget {
  const SpinMakan({super.key});

  @override
  State<SpinMakan> createState() => _SpinMakanState();
}

class _SpinMakanState extends State<SpinMakan>
    with SingleTickerProviderStateMixin {
  static const menu = [
    'Nasi goreng', 'Coto', 'Bakso', 'Mie ayam',
    'Ayam geprek', 'Sate', 'Ikan bakar', 'Gado-gado',
  ];

  late final AnimationController anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  Animation<double> putar = const AlwaysStoppedAnimation(0);
  String hasil = 'Mau makan apa?';
  bool berputar = false;

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  void acak() {
    final pilih = Random().nextInt(menu.length);
    final irisan = 2 * pi / menu.length;
    final awal = putar.value;
    final akhir = awal + 10 * pi + ((-(pilih + 0.5) * irisan - awal) % (2 * pi));
    setState(() {
      berputar = true;
      hasil = 'Memutar...';
      putar = Tween(begin: awal, end: akhir)
          .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic));
    });
    anim.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        berputar = false;
        hasil = menu[pilih];
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Spin Makan')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                children: [
                  Text(
                    hasil,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: skema.primary,
                        ),
                  ),
                  const SizedBox(height: 16),
                  const Icon(Icons.arrow_drop_down_rounded,
                      size: 48, color: emas),
                  AspectRatio(
                    aspectRatio: 1,
                    child: AnimatedBuilder(
                      animation: anim,
                      builder: (_, child) =>
                          Transform.rotate(angle: putar.value, child: child),
                      child: const CustomPaint(painter: _Roda(menu)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: berputar ? null : acak,
                    icon: const Icon(Icons.casino_rounded),
                    label: const Text('Acak'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _warna = [
  Color(0xFFE8833A),
  Color(0xFF1C9C9C),
  Color(0xFFD9405A),
  Color(0xFF2F55D4),
  Color(0xFF9B3F91),
  Color(0xFF2E9E62),
  Color(0xFFE5307F),
  Color(0xFF1789C9),
];

class _Roda extends CustomPainter {
  const _Roda(this.menu);
  final List<String> menu;

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = size.center(Offset.zero);
    final r = size.width / 2;
    final irisan = 2 * pi / menu.length;
    for (var i = 0; i < menu.length; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: pusat, radius: r),
        -pi / 2 + i * irisan,
        irisan,
        true,
        Paint()..color = _warna[i % _warna.length],
      );
      canvas.save();
      canvas.translate(pusat.dx, pusat.dy);
      canvas.rotate(-pi / 2 + (i + 0.5) * irisan);
      final teks = TextPainter(
        text: TextSpan(
          text: menu[i],
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: r * 0.085,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: r * 0.65);
      teks.paint(canvas, Offset(r * 0.28, -teks.height / 2));
      canvas.restore();
    }
    canvas.drawCircle(
      pusat,
      r - 3,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = emas,
    );
    canvas.drawCircle(pusat, r * 0.14, Paint()..color = emas);
  }

  @override
  bool shouldRepaint(_Roda lama) => false;
}
