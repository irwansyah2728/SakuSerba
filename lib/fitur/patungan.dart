import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'pratinjau.dart';
import 'simpan.dart';

class Patungan extends StatefulWidget {
  const Patungan({super.key});

  @override
  State<Patungan> createState() => _PatunganState();
}

class _PatunganState extends State<Patungan> {
  bool beda = false;
  int total = 0;
  int orang = 2;
  int tambahan = 0;
  final daftar = <(String, int)>[];
  final nama = TextEditingController();
  final nominal = TextEditingController();

  @override
  void dispose() {
    nama.dispose();
    nominal.dispose();
    super.dispose();
  }

  int get tiap => (total / orang).ceil();

  /// Bagian satu orang, sudah termasuk biaya tambahan yang dibagi rata.
  int bagian(int i) => daftar[i].$2 + (tambahan / daftar.length).ceil();

  void tambah() {
    final n = angka(nominal.text);
    if (n <= 0) {
      pesanSingkat(context, 'Isi nominalnya dulu');
      return;
    }
    final siapa =
        nama.text.trim().isEmpty ? 'Orang ${daftar.length + 1}' : nama.text.trim();
    setState(() => daftar.add((siapa, n)));
    nama.clear();
    nominal.clear();
  }

  Future<void> kirim() async {
    final teks = StringBuffer('Patungan\n');
    if (beda) {
      for (var i = 0; i < daftar.length; i++) {
        teks.writeln('- ${daftar[i].$1}: ${rupiah(bagian(i))}');
      }
    } else {
      teks.writeln('Total ${rupiah(total)} untuk $orang orang');
      teks.writeln('Tiap orang: ${rupiah(tiap)}');
    }
    final ok = await launchUrl(
      Uri.parse('https://wa.me/?text=${Uri.encodeComponent(teks.toString())}'),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) pesanSingkat(context, 'WhatsApp tidak bisa dibuka');
  }

  @override
  Widget build(BuildContext context) {
    final jumlahSemua = [
      for (var i = 0; i < daftar.length; i++) bagian(i),
    ].fold(0, (a, b) => a + b);
    return Scaffold(
      appBar: AppBar(title: const Text('Patungan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Bagi rata'),
                selected: !beda,
                onSelected: (_) => setState(() => beda = false),
              ),
              ChoiceChip(
                label: const Text('Beda per orang'),
                selected: beda,
                onSelected: (_) => setState(() => beda = true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!beda) ...[
            TextFormField(
              key: const ValueKey('total'),
              initialValue: total == 0 ? '' : '$total',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total tagihan',
                prefixText: 'Rp ',
              ),
              onChanged: (v) => setState(() => total = angka(v)),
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
                    Text(rupiah(tiap),
                        style: Theme.of(context).textTheme.headlineMedium),
                  ],
                ),
              ),
            ),
          ] else ...[
            TextField(
              controller: nama,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nominal,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => tambah(),
              decoration: InputDecoration(
                labelText: 'Pesanannya (Rp)',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_rounded),
                  onPressed: tambah,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('tambahan'),
              initialValue: tambahan == 0 ? '' : '$tambahan',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Pajak / ongkir, dibagi rata (boleh kosong)'),
              onChanged: (v) => setState(() => tambahan = angka(v)),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < daftar.length; i++)
              Card(
                child: ListTile(
                  title: Text(daftar[i].$1),
                  subtitle: Text(rupiah(bagian(i))),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => daftar.removeAt(i)),
                  ),
                ),
              ),
            Text('Jumlah semua: ${rupiah(jumlahSemua)}',
                style: Theme.of(context).textTheme.titleMedium),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: (beda ? daftar.isEmpty : total == 0) ? null : kirim,
            icon: const Icon(Icons.send_rounded),
            label: const Text('Kirim ke WhatsApp'),
          ),
        ],
      ),
    );
  }
}
