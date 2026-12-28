import 'package:flutter/material.dart';
import 'kerangka.dart';
import 'setelan.dart';

class Kunci extends StatefulWidget {
  const Kunci({super.key, required this.setelan});
  final Setelan setelan;

  @override
  State<Kunci> createState() => _KunciState();
}

class _KunciState extends State<Kunci> {
  String? salah;

  void cek(String v) {
    if (v.length < 4) return;
    if (v != widget.setelan.prefs.getString('pin')) {
      setState(() => salah = 'PIN salah');
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Kerangka(setelan: widget.setelan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              const Icon(Icons.lock_rounded, size: 64),
              const SizedBox(height: 16),
              const Text('Masukkan PIN'),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                obscureText: true,
                maxLength: 4,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                onChanged: cek,
                decoration: InputDecoration(errorText: salah),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
