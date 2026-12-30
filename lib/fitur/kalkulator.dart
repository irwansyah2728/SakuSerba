import 'dart:math';
import 'package:flutter/material.dart';
import 'pratinjau.dart';
import 'simpan.dart';

double _desimal(String s) =>
    double.tryParse(s.trim().replaceAll(',', '.')) ?? 0;

String _rapi(double v) {
  if (!v.isFinite) return '-';
  final s = v.toStringAsFixed(4);
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

Widget _isian(String label, ValueChanged<String> ubah) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
        onChanged: ubah,
      ),
    );

Widget _hasil(BuildContext context, String teks) => Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(teks, style: Theme.of(context).textTheme.titleMedium),
      ),
    );

class Kalkulator extends StatelessWidget {
  const Kalkulator({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kalkulator'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Hitung'),
              Tab(text: 'Zakat'),
              Tab(text: 'Diskon'),
              Tab(text: 'Cicilan'),
              Tab(text: 'Satuan'),
              Tab(text: 'Nilai'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _Biasa(),
            _Zakat(),
            _Diskon(),
            _Cicilan(),
            _Satuan(),
            _Nilai()
          ],
        ),
      ),
    );
  }
}

class _Diskon extends StatefulWidget {
  const _Diskon();

  @override
  State<_Diskon> createState() => _DiskonState();
}

class _DiskonState extends State<_Diskon> {
  int harga = 0;
  double d1 = 0, d2 = 0;

  @override
  Widget build(BuildContext context) {
    final akhir = (harga * (1 - d1 / 100) * (1 - d2 / 100)).round();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _isian('Harga (Rp)', (v) => setState(() => harga = angka(v))),
        _isian('Diskon (%)',
            (v) => setState(() => d1 = _desimal(v).clamp(0, 100).toDouble())),
        _isian('Diskon tambahan (%)',
            (v) => setState(() => d2 = _desimal(v).clamp(0, 100).toDouble())),
        _hasil(context,
            'Bayar: ${rupiah(akhir)}\nHemat: ${rupiah(harga - akhir)}'),
      ],
    );
  }
}

class _Cicilan extends StatefulWidget {
  const _Cicilan();

  @override
  State<_Cicilan> createState() => _CicilanState();
}

class _CicilanState extends State<_Cicilan> {
  int pokok = 0;
  int bulan = 0;
  double bunga = 0;
  bool anuitas = false;

  @override
  Widget build(BuildContext context) {
    var per = 0.0;
    if (pokok > 0 && bulan > 0) {
      final r = bunga / 100 / 12;
      if (r == 0) {
        per = pokok / bulan;
      } else if (anuitas) {
        per = pokok * r / (1 - pow(1 + r, -bulan));
      } else {
        per = pokok / bulan + pokok * r;
      }
    }
    final total = (per * bulan).round();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _isian('Pinjaman (Rp)', (v) => setState(() => pokok = angka(v))),
        _isian('Bunga per tahun (%)',
            (v) => setState(() => bunga = _desimal(v))),
        _isian('Lama (bulan)', (v) => setState(() => bulan = angka(v))),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(anuitas ? 'Bunga anuitas' : 'Bunga flat'),
          value: anuitas,
          onChanged: (v) => setState(() => anuitas = v),
        ),
        _hasil(
            context,
            'Cicilan per bulan: ${rupiah(per.round())}\n'
            'Total bayar: ${rupiah(total)}'),
        const Text('Perkiraan saja, belum termasuk biaya admin.'),
      ],
    );
  }
}

const _satuan = <String, Map<String, double>>{
  'Panjang': {'mm': .001, 'cm': .01, 'm': 1, 'km': 1000, 'inci': .0254},
  'Berat': {'gram': .001, 'ons': .1, 'kg': 1, 'kuintal': 100, 'ton': 1000},
  'Data': {'KB': 1, 'MB': 1024, 'GB': 1048576, 'TB': 1073741824},
  'Waktu': {'detik': 1, 'menit': 60, 'jam': 3600, 'hari': 86400},
};

class _Satuan extends StatefulWidget {
  const _Satuan();

  @override
  State<_Satuan> createState() => _SatuanState();
}

class _SatuanState extends State<_Satuan> {
  String jenis = 'Panjang';
  String dari = 'm';
  double nilai = 0;

  @override
  Widget build(BuildContext context) {
    final daftar = _satuan[jenis]!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final j in _satuan.keys)
              ChoiceChip(
                label: Text(j),
                selected: jenis == j,
                onSelected: (_) => setState(() {
                  jenis = j;
                  dari = _satuan[j]!.keys.first;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _isian('Angka', (v) => setState(() => nilai = _desimal(v))),
        const Text('Dari satuan'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final s in daftar.keys)
              ChoiceChip(
                label: Text(s),
                selected: dari == s,
                onSelected: (_) => setState(() => dari = s),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _hasil(
          context,
          [
            for (final e in daftar.entries)
              if (e.key != dari)
                '${_rapi(nilai * daftar[dari]! / e.value)} ${e.key}',
          ].join('\n'),
        ),
      ],
    );
  }
}

const _bobot = <String, double>{
  'A': 4, 'A-': 3.7, 'B+': 3.3, 'B': 3, 'B-': 2.7, //
  'C+': 2.3, 'C': 2, 'D': 1, 'E': 0,
};

class _Nilai extends StatefulWidget {
  const _Nilai();

  @override
  State<_Nilai> createState() => _NilaiState();
}

class _NilaiState extends State<_Nilai> {
  String teks = '';
  final matkul = <(int, String)>[];
  int sks = 3;

  @override
  Widget build(BuildContext context) {
    final angkaNilai = teks
        .split(RegExp(r'[\s;]+'))
        .map((s) => double.tryParse(s.replaceAll(',', '.')))
        .whereType<double>()
        .toList();
    final rata = angkaNilai.isEmpty
        ? 0.0
        : angkaNilai.reduce((a, b) => a + b) / angkaNilai.length;
    final totalSks = matkul.fold(0, (t, m) => t + m.$1);
    final mutu = matkul.fold(0.0, (t, m) => t + m.$1 * _bobot[m.$2]!);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          decoration: const InputDecoration(
              labelText: 'Nilai (pisahkan dengan spasi)'),
          onChanged: (v) => setState(() => teks = v),
        ),
        _hasil(context, 'Rata-rata: ${_rapi(rata)}'),
        const SizedBox(height: 16),
        const Text('IPK: pilih SKS lalu ketuk huruf nilainya'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (var s = 1; s <= 6; s++)
              ChoiceChip(
                label: Text('$s SKS'),
                selected: sks == s,
                onSelected: (_) => setState(() => sks = s),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final h in _bobot.keys)
              ActionChip(
                label: Text(h),
                onPressed: () => setState(() => matkul.add((sks, h))),
              ),
          ],
        ),
        for (var i = 0; i < matkul.length; i++)
          ListTile(
            title: Text('${matkul[i].$1} SKS - ${matkul[i].$2}'),
            trailing: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(() => matkul.removeAt(i)),
            ),
          ),
        _hasil(context,
            'IPK: ${totalSks == 0 ? '-' : (mutu / totalSks).toStringAsFixed(2)}'),
      ],
    );
  }
}

/// Menghitung deretan seperti 12+3×4. Kali dan bagi didahulukan.
double? _hitung(String s) {
  var total = 0.0, suku = 0.0;
  var tandaSuku = 1.0;
  var operasi = '';
  final pola = RegExp(r'([+−×÷]?)(-?[0-9]*[.,]?[0-9]+(?:e[+-]?[0-9]+)?)');
  for (final m in pola.allMatches(s)) {
    final op = m[1]!;
    final n = _desimal(m[2]!);
    if (op == '×') {
      suku *= n;
    } else if (op == '÷') {
      suku /= n;
    } else {
      total += tandaSuku * suku;
      operasi = op;
      tandaSuku = operasi == '−' ? -1 : 1;
      suku = n;
    }
  }
  final hasil = total + tandaSuku * suku;
  return hasil.isFinite ? hasil : null;
}

class _Biasa extends StatefulWidget {
  const _Biasa();

  @override
  State<_Biasa> createState() => _BiasaState();
}

class _BiasaState extends State<_Biasa> {
  String teks = '';

  static const tombol = [
    'C', '⌫', '%', '÷', //
    '7', '8', '9', '×',
    '4', '5', '6', '−',
    '1', '2', '3', '+',
    '00', '0', ',', '=',
  ];
  static const _operasi = '+−×÷';

  void tekan(String t) {
    setState(() {
      final akhir = teks.isEmpty ? '' : teks[teks.length - 1];
      if (t == 'C') {
        teks = '';
      } else if (t == '⌫') {
        if (teks.isNotEmpty) teks = teks.substring(0, teks.length - 1);
      } else if (t == '=') {
        final h = _hitung(teks);
        teks = h == null ? '' : _rapi(h).replaceAll('.', ',');
      } else if (t == '%') {
        final m = RegExp(r'[0-9]*,?[0-9]+$').firstMatch(teks);
        if (m != null) {
          teks = teks.substring(0, m.start) +
              _rapi(_desimal(m[0]!) / 100).replaceAll('.', ',');
        }
      } else if (_operasi.contains(t)) {
        if (teks.isEmpty) return;
        if (_operasi.contains(akhir)) {
          teks = teks.substring(0, teks.length - 1);
        }
        teks += t;
      } else {
        if (teks.length < 40) teks += t;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final gaya = Theme.of(context).textTheme;
    final h = _hitung(teks);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(teks.isEmpty ? '0' : teks,
            textAlign: TextAlign.right, style: gaya.headlineMedium),
        Text(teks.isEmpty || h == null ? ' ' : '= ${_rapi(h).replaceAll('.', ',')}',
            textAlign: TextAlign.right, style: gaya.titleMedium),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.3,
          children: [
            for (final t in tombol)
              FilledButton.tonal(
                style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => tekan(t),
                child: Text(t, style: const TextStyle(fontSize: 22)),
              ),
          ],
        ),
      ],
    );
  }
}

class _Zakat extends StatefulWidget {
  const _Zakat();

  @override
  State<_Zakat> createState() => _ZakatState();
}

class _ZakatState extends State<_Zakat> {
  int jenis = 0;
  int emas = 0, harta = 0, utang = 0, gaji = 0, orang = 1, beras = 0;

  Widget kolom(String kunci, String label, int awal, ValueChanged<int> ubah) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: ValueKey(kunci),
          initialValue: awal == 0 ? '' : '$awal',
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: label),
          onChanged: (v) => setState(() => ubah(angka(v))),
        ),
      );

  String get hasil {
    if (jenis == 2) {
      final kg = orang * 2.5;
      return 'Beras: ${_rapi(kg)} kg\nSetara uang: ${rupiah((kg * beras).round())}';
    }
    if (emas == 0) return 'Isi harga emas per gram dulu';
    final nisab = jenis == 0 ? emas * 85 : (emas * 85 / 12).round();
    final kena = jenis == 0 ? harta - utang : gaji;
    final wajib = kena >= nisab;
    return 'Nisab: ${rupiah(nisab)}\n'
        '${wajib ? 'Zakat 2,5%: ${rupiah((kena * 0.025).round())}' : 'Belum mencapai nisab'}';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (i, j)
                in const ['Harta (maal)', 'Penghasilan', 'Fitrah'].indexed)
              ChoiceChip(
                label: Text(j),
                selected: jenis == i,
                onSelected: (_) => setState(() => jenis = i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (jenis != 2)
          kolom('emas', 'Harga emas per gram hari ini (Rp)', emas,
              (v) => emas = v),
        if (jenis == 0) ...[
          kolom('harta', 'Tabungan, emas, dan harta simpanan (Rp)', harta,
              (v) => harta = v),
          kolom('utang', 'Utang jatuh tempo (Rp)', utang, (v) => utang = v),
        ],
        if (jenis == 1)
          kolom('gaji', 'Penghasilan per bulan (Rp)', gaji, (v) => gaji = v),
        if (jenis == 2) ...[
          kolom('orang', 'Jumlah jiwa', orang, (v) => orang = v),
          kolom('beras', 'Harga beras per kg (Rp)', beras, (v) => beras = v),
        ],
        _hasil(context, hasil),
        const Text(
          'Perkiraan saja. Zakat harta berlaku setelah dimiliki satu tahun. '
          'Cek ketentuan terbaru ke BAZNAS atau amil setempat.',
        ),
      ],
    );
  }
}
