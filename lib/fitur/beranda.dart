import 'dart:convert';
import 'package:flutter/material.dart';
import '../efek.dart';
import '../pengingat.dart';
import '../setelan.dart';
import '../tampilan.dart';
import 'bantuan.dart';
import 'cadangan.dart';
import 'daftar_fitur.dart';
import 'pratinjau.dart';
import 'simpan.dart';

const _namaHari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu', //
];

String _jam(DateTime d) {
  final jam = '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
  return d.day == DateTime.now().day
      ? jam
      : '${_namaHari[d.weekday - 1]} $jam';
}

class Beranda extends StatefulWidget {
  const Beranda({super.key, required this.setelan});
  final Setelan setelan;

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  String cari = '';

  static const aksi = ['sertifikat', 'qr', 'fotopdf', 'keuangan'];

  @override
  void initState() {
    super.initState();
    final p = widget.setelan.prefs;
    if (p.getInt('backupTerakhir') == null) {
      p.setInt('backupTerakhir', DateTime.now().millisecondsSinceEpoch);
    }
  }

  String get sapaan {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat pagi';
    if (jam < 15) return 'Selamat siang';
    if (jam < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  List<(IconData, String)> agenda() {
    final p = widget.setelan.prefs;
    final kini = DateTime.now();
    final tugas = bacaData(p, 'tugas').where((t) =>
        t['s'] != true &&
        t['d'] != null &&
        (t['d'] as String).compareTo(hari(kini)) <= 0);
    final jadwal =
        bacaData(p, 'jadwal').where((j) => j['h'] == kini.weekday - 1);
    final nanti = <(DateTime, String)>[];
    for (final t in bacaData(p, 'tugas')) {
      final kapan = Pengingat.waktu(t);
      if (t['s'] != true && kapan != null) nanti.add((kapan, '${t['t']}'));
    }
    for (var i = 0; i < 8; i++) {
      final tgl = DateTime(kini.year, kini.month, kini.day + i);
      for (final r in bacaData(p, 'rutin')) {
        final j = Pengingat.jamMulai('${r['j']}');
        if (r['a'] == true && j != null) {
          nanti.add((
            DateTime(tgl.year, tgl.month, tgl.day, j.$1, j.$2),
            '${r['n']}'
          ));
        }
      }
      for (final x in bacaData(p, 'jadwal')) {
        final j = Pengingat.jamMulai('${x['j']}');
        if (x['g'] == true && x['h'] == tgl.weekday - 1 && j != null) {
          nanti.add((
            DateTime(tgl.year, tgl.month, tgl.day, j.$1, j.$2),
            '${x['m']}'
          ));
        }
      }
    }
    nanti.removeWhere((x) => !x.$1.isAfter(kini));
    nanti.sort((a, b) => a.$1.compareTo(b.$1));
    return [
      for (final t in tugas.take(3))
        (Icons.task_alt_rounded, 'Tugas: ${t['t']}'),
      for (final j in jadwal.take(3))
        (Icons.calendar_month_rounded, '${j['j']} ${j['m']}'),
      if (nanti.isNotEmpty)
        (
          Pengingat.pakaiAlarm(p)
              ? Icons.alarm_rounded
              : Icons.notifications_rounded,
          'Berikutnya ${_jam(nanti.first.$1)} ${nanti.first.$2}',
        ),
    ];
  }

  Widget kartu(List<Widget> isi) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: isi,
          ),
        ),
      );

  Widget ringkasanUang() {
    final p = widget.setelan.prefs;
    final data = bacaData(p, 'keuangan');
    final bulan = hari(DateTime.now()).substring(0, 7);
    var saldo = 0, masuk = 0, keluar = 0;
    for (final d in data) {
      final n = d['n'] as int;
      final m = d['m'] == true;
      saldo += m ? n : -n;
      if ((d['d'] as String).startsWith(bulan)) {
        if (m) {
          masuk += n;
        } else {
          keluar += n;
        }
      }
    }
    final sembunyi = p.getBool('sembunyiUang') ?? false;
    String uang(int n) => sembunyi ? 'Rp ••••••' : rupiah(n);
    return kartu([
      Row(
        children: [
          const Expanded(child: Text('Saldo')),
          IconButton(
            tooltip: 'Sembunyikan angka',
            icon: Icon(sembunyi
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded),
            onPressed: () async {
              await p.setBool('sembunyiUang', !sembunyi);
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      Text(uang(saldo),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('Bulan ini: masuk ${uang(masuk)}'),
      Text('Bulan ini: keluar ${uang(keluar)}'),
    ]);
  }

  Widget petak(List<String> ids) {
    return LayoutBuilder(
      builder: (_, c) => Wrap(
        spacing: 8,
        runSpacing: 14,
        children: [
          for (var i = 0; i < ids.length; i++)
            SizedBox(
              width: (c.maxWidth - 24) / 4,
              child: Muncul(
                urutan: i,
                child: Tekan(
                  onTap: () => bukaFitur(context, widget.setelan, ids[i]),
                  child: Column(
                    children: [
                      IkonFitur(id: ids[i], sisi: 64),
                      const SizedBox(height: 6),
                      Text(
                        daftarFitur[ids[i]]!.judul,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final setelan = widget.setelan;
    final p = setelan.prefs;
    final judul =
        tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800);
    final favorit = setelan.favorit;
    final terakhir = [
      for (final id in p.getStringList('terakhir') ?? <String>[])
        if (daftarFitur.containsKey(id)) id,
    ];
    final tampil = setelan.urutan.where((id) {
      final f = daftarFitur[id]!;
      return '${f.judul} ${f.info}'.toLowerCase().contains(cari.toLowerCase());
    }).toList();
    final nama = p.getString('profilNama') ?? '';
    final foto = p.getString('profilFoto');
    final kini = DateTime.now();
    final hariIni = agenda();
    final lamaBackup = kini.millisecondsSinceEpoch -
        (p.getInt('backupTerakhir') ?? kini.millisecondsSinceEpoch);
    final perluBackup = (p.getBool('ingatBackup') ?? true) &&
        lamaBackup > const Duration(days: 7).inMilliseconds;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          Row(
            children: [
              Image.asset('assets/logo.png', width: 46, height: 46),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => cari = v),
                  decoration: const InputDecoration(
                    hintText: 'Cari fitur',
                    isDense: true,
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Bantuan',
                icon: const Icon(Icons.question_mark_rounded),
                onPressed: () => bukaBantuan(context, setelan),
              ),
              TombolPengaturan(setelan: setelan),
            ],
          ),
          const SizedBox(height: 22),
          if (cari.isNotEmpty) ...[
            if (tampil.isEmpty) const Text('Fitur tidak ditemukan.'),
            for (final id in tampil)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KartuFitur(
                    key: ValueKey(id), setelan: setelan, id: id),
              ),
          ] else ...[
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage:
                      foto == null ? null : MemoryImage(base64Decode(foto)),
                  child: foto == null
                      ? const Icon(Icons.person_rounded, size: 34)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama.isEmpty ? '$sapaan 👋' : '$sapaan,\n$nama 👋',
                        style: tema.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text('${_namaHari[kini.weekday - 1]}, '
                          '${tanggalPanjang(kini)}'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Muncul(
              urutan: 0,
              child: kartu([
                Text('Hari ini', style: judul),
                const SizedBox(height: 8),
                if (hariIni.isEmpty) const Text('Tidak ada agenda hari ini.'),
                for (final a in hariIni)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(a.$1,
                            size: 20, color: tema.colorScheme.primary),
                        const SizedBox(width: 10),
                        Expanded(child: Text(a.$2)),
                      ],
                    ),
                  ),
              ]),
            ),
            if (perluBackup) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.backup_rounded),
                  title: const Text('Saatnya backup data'),
                  subtitle: const Text('Sudah lebih dari seminggu'),
                  onTap: () async {
                    await Cadangan(setelan: setelan).simpan(context);
                    if (mounted) setState(() {});
                  },
                ),
              ),
            ],
            const SizedBox(height: 22),
            Text('Aksi cepat', style: judul),
            const SizedBox(height: 12),
            petak(favorit.isEmpty ? aksi : favorit),
            const SizedBox(height: 22),
            Muncul(urutan: 2, child: ringkasanUang()),
            if (terakhir.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text('Terakhir dipakai', style: judul),
              const SizedBox(height: 12),
              petak(terakhir),
            ],
          ],
        ],
      ),
    );
  }
}
