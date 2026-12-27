import 'package:flutter/material.dart';
import 'kerangka.dart';
import 'setelan.dart';
import 'tema.dart';

class Splash extends StatefulWidget {
  const Splash({super.key, required this.setelan});
  final Setelan setelan;

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    anim.forward().whenComplete(() {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Kerangka(setelan: widget.setelan)),
      );
    });
  }

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final masuk = CurvedAnimation(
      parent: anim,
      curve: const Interval(0, 0.6, curve: Curves.easeOutCubic),
    );
    return Scaffold(
      backgroundColor: navy,
      body: Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF23B5FF), Color(0xFF1537EB)],
          ),
        ),
        child: FadeTransition(
          opacity: masuk,
          child: ScaleTransition(
            scale: Tween(begin: 0.8, end: 1.0).animate(masuk),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/logo.png', width: 120, height: 120),
                const SizedBox(height: 16),
                const Text(
                  'SakuSerba',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text('Serba ada di saku', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
