import 'package:flutter/material.dart';

class PapanSkor extends StatefulWidget {
  const PapanSkor({super.key});

  @override
  State<PapanSkor> createState() => _PapanSkorState();
}

class _PapanSkorState extends State<PapanSkor> {
  final skor = [0, 0];

  Widget tim(int i) {
    return Expanded(
      child: Card(
        child: InkWell(
          onTap: () => setState(() => skor[i]++),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                TextFormField(
                  initialValue: 'Tim ${i + 1}',
                  textAlign: TextAlign.center,
                ),
                FittedBox(
                  child: Text('${skor[i]}',
                      style: const TextStyle(
                          fontSize: 96, fontWeight: FontWeight.w800)),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_rounded),
                  onPressed:
                      skor[i] > 0 ? () => setState(() => skor[i]--) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Papan Skor')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Ketuk kartu untuk tambah poin'),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [tim(0), const SizedBox(width: 12), tim(1)],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => setState(() => skor.fillRange(0, 2, 0)),
                child: const Text('Mulai ulang'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
