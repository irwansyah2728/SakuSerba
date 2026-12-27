import 'package:flutter/material.dart';

class Patungan extends StatefulWidget {
  const Patungan({super.key});

  @override
  State<Patungan> createState() => _PatunganState();
}

class _PatunganState extends State<Patungan> {
  int total = 0;
  int orang = 2;

  @override
  Widget build(BuildContext context) {
    final tiap = (total / orang).ceil();
    final teks = tiap.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
    return Scaffold(
      appBar: AppBar(title: const Text('Patungan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Total tagihan',
              prefixText: 'Rp ',
            ),
            onChanged: (v) => setState(() => total =
                int.tryParse(v.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: Text('Jumlah orang')),
              IconButton(
                icon: const Icon(Icons.remove_circle_rounded),
                onPressed: orang > 1 ? () => setState(() => orang--) : null,
              ),
              Text('$orang'),
              IconButton(
                icon: const Icon(Icons.add_circle_rounded),
                onPressed: () => setState(() => orang++),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text('Tiap orang bayar'),
                  Text('Rp $teks',
                      style: Theme.of(context).textTheme.headlineMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
