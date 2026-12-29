import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'kerangka.dart';
import 'kunci.dart';
import 'setelan.dart';

class Splash extends StatefulWidget {
  const Splash({super.key, required this.setelan});
  final Setelan setelan;

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  static const judul = 'SakuSerba';
  late final AnimationController anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  bool sudahPindah = false;

  @override
  void initState() {
    super.initState();
    anim.forward().whenComplete(pindah);
  }

  /// Dipanggil saat animasi selesai atau layar diketuk.
  void pindah() {
    if (!mounted || sudahPindah) return;
    sudahPindah = true;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) =>
            widget.setelan.prefs.getString('pin') == null
                ? Kerangka(setelan: widget.setelan)
                : Kunci(setelan: widget.setelan),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  /// Nilai 0-1 untuk bagian waktu tertentu dari animasi.
  double waktu(double awal, double akhir, [Curve kurva = Curves.easeOut]) =>
      Interval(awal, akhir, curve: kurva).transform(anim.value);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: pindah,
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              radius: 1.1,
              colors: [Color(0xFF1B4BE0), Color(0xFF0B1B3F), Color(0xFF03060F)],
            ),
          ),
          child: AnimatedBuilder(
            animation: anim,
            builder: (_, __) => Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _Cahaya(anim.value)),
                Align(
                  alignment: const Alignment(0, -0.12),
                  child: logo(),
                ),
                Align(
                  alignment: const Alignment(0, 0.3),
                  child: tulisan(),
                ),
                Align(
                  alignment: const Alignment(0, 0.75),
                  child: garis(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Logo berputar seperti koin, lalu disapu kilau.
  Widget logo() {
    final muncul = waktu(0.05, 0.45, Curves.easeOutBack);
    final putar = 1 - waktu(0.05, 0.5, Curves.easeOutCubic);
    final x = -2 + 4 * waktu(0.5, 0.78, Curves.easeInOut);
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateY(putar * math.pi * 2),
      child: Transform.scale(
        scale: muncul,
        child: ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (kotak) => LinearGradient(
            begin: Alignment(x - 0.5, -0.5),
            end: Alignment(x + 0.5, 0.5),
            colors: const [
              Color(0x00FFFFFF),
              Color(0xCCFFFFFF),
              Color(0x00FFFFFF),
            ],
          ).createShader(kotak),
          child: Image.asset('assets/logo.png', width: 160, height: 160),
        ),
      ),
    );
  }

  /// Huruf melompat masuk satu per satu.
  Widget tulisan() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < judul.length; i++)
              Opacity(
                opacity: waktu(0.35 + i * 0.035, 0.47 + i * 0.035),
                child: Transform.translate(
                  offset: Offset(
                    0,
                    40 *
                        (1 -
                            waktu(0.35 + i * 0.035, 0.57 + i * 0.035,
                                    Curves.easeOutBack)),
                  ),
                  child: Text(
                    judul[i],
                    style: TextStyle(
                      color: i < 4 ? Colors.white : const Color(0xFF6FD3FF),
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Opacity(
          opacity: waktu(0.68, 0.9),
          child: Text(
            'Serba ada di saku',
            style: TextStyle(
              color: Colors.white70,
              letterSpacing: 6 - 4 * waktu(0.68, 0.95),
            ),
          ),
        ),
      ],
    );
  }

  Widget garis() => SizedBox(
        width: 160,
        child: LinearProgressIndicator(
          value: anim.value,
          minHeight: 4,
          borderRadius: BorderRadius.circular(4),
          color: const Color(0xFF6FD3FF),
          backgroundColor: Colors.white12,
        ),
      );
}

/// Cincin cahaya yang melebar dan bintang yang melayang.
class _Cahaya extends CustomPainter {
  _Cahaya(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = Offset(size.width / 2, size.height * 0.44);
    for (var i = 0; i < 3; i++) {
      final t = ((v - 0.2 - i * 0.14) / 0.5).clamp(0.0, 1.0);
      if (t == 0 || t == 1) continue;
      canvas.drawCircle(
        pusat,
        70 + 190 * t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - t)
          ..color = const Color(0xFF6FD3FF).withValues(alpha: 1 - t),
      );
    }
    final acak = math.Random(3);
    for (var i = 0; i < 60; i++) {
      final x = acak.nextDouble() * size.width;
      final y = (acak.nextDouble() * size.height -
              v * (40 + acak.nextDouble() * 90)) %
          size.height;
      final kelip = 0.5 + 0.5 * math.sin(v * 14 + i);
      canvas.drawCircle(
        Offset(x, y),
        0.8 + acak.nextDouble() * 1.8,
        Paint()..color = Colors.white.withValues(alpha: 0.6 * kelip),
      );
    }
  }

  @override
  bool shouldRepaint(_Cahaya lama) => lama.v != v;
}
