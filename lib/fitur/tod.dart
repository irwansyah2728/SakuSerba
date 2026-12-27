import 'dart:math';
import 'package:flutter/material.dart';

class TruthOrDare extends StatefulWidget {
  const TruthOrDare({super.key});

  @override
  State<TruthOrDare> createState() => _TruthOrDareState();
}

class _TruthOrDareState extends State<TruthOrDare> {
  static const truth = [
    'Apa kebiasaan anehmu?',
    'Kapan terakhir kali kamu bohong kecil?',
    'Siapa yang paling sering kamu chat?',
    'Apa hal paling memalukan di sekolah?',
    'Makanan apa yang diam-diam kamu benci?',
    'Apa cita-citamu waktu kecil?',
  ];
  static const dare = [
    'Tiru suara kucing 10 detik.',
    'Bicara pakai logat lain selama satu ronde.',
    'Puji orang di sebelah kananmu.',
    'Joget tanpa musik 15 detik.',
    'Sebut 5 buah dalam 5 detik.',
    'Buat pantun sekarang juga.',
  ];
  String hasil = 'Pilih Truth atau Dare';

  void ambil(List<String> daftar) =>
      setState(() => hasil = daftar[Random().nextInt(daftar.length)]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Truth or Dare')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(hasil,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 32),
              FilledButton(
                  onPressed: () => ambil(truth), child: const Text('Truth')),
              const SizedBox(height: 12),
              FilledButton(
                  onPressed: () => ambil(dare), child: const Text('Dare')),
            ],
          ),
        ),
      ),
    );
  }
}
