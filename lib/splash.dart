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
    duration: const Duration(milliseconds: 2000),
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

  Animation<double> waktu(double awal, double akhir,
          [Curve kurva = Curves.easeOut]) =>
      CurvedAnimation(parent: anim, curve: Interval(awal, akhir, curve: kurva));

  @override
  Widget build(BuildContext context) {
    final kilau = waktu(0.4, 0.8, Curves.easeInOut);
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: pindah,
        child: Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF23B5FF), Color(0xFF1537EB)],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: waktu(0, 0.45, Curves.easeOutBack),
                child: AnimatedBuilder(
                  animation: kilau,
                  builder: (_, anak) => ShaderMask(
                    blendMode: BlendMode.srcATop,
                    shaderCallback: (kotak) {
                      final x = -2 + 4 * kilau.value;
                      return LinearGradient(
                        begin: Alignment(x - 0.5, -0.5),
                        end: Alignment(x + 0.5, 0.5),
                        colors: const [
                          Color(0x00FFFFFF),
                          Color(0xCCFFFFFF),
                          Color(0x00FFFFFF),
                        ],
                      ).createShader(kotak);
                    },
                    child: anak,
                  ),
                  child:
                      Image.asset('assets/logo.png', width: 160, height: 160),
                ),
              ),
              const SizedBox(height: 20),
              SlideTransition(
                position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                    .animate(waktu(0.4, 0.75, Curves.easeOutCubic)),
                child: FadeTransition(
                  opacity: waktu(0.4, 0.75),
                  child: const Text(
                    judul,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              FadeTransition(
                opacity: waktu(0.7, 0.95),
                child: const Text(
                  'Serba ada di saku',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
