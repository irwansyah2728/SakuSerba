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
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    anim.forward().whenComplete(() {
      if (!mounted) return;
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
    });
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
    final logo = waktu(0, 0.5, Curves.elasticOut);
    return Scaffold(
      body: Container(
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
            RotationTransition(
              turns: Tween(begin: -0.25, end: 0.0)
                  .animate(waktu(0, 0.45, Curves.easeOutBack)),
              child: ScaleTransition(
                scale: logo,
                child:
                    Image.asset('assets/logo.png', width: 140, height: 140),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < judul.length; i++)
                  FadeTransition(
                    opacity: waktu(0.35 + i * 0.04, 0.5 + i * 0.04),
                    child: Text(
                      judul[i],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            FadeTransition(
              opacity: waktu(0.75, 0.95),
              child: const Text(
                'Serba ada di saku',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
