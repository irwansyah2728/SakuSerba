import 'package:flutter/material.dart';
import '../setelan.dart';
import 'daftar_fitur.dart';

const _cara = <String, String>{
  'sertifikat': 'Pilih template, isi nama (satu baris satu orang), tambah '
      'logo dan tanda tangan, lalu Buat PDF. Teks dalam tanda kutip pada '
      'keterangan otomatis berwarna.',
  'catatan': 'Tulis lalu ketuk +. Ketuk catatan untuk beri judul, warna, atau sematkan.',
  'spin': 'Putar roda kalau bingung mau makan apa.',
  'patungan': 'Bagi rata atau isi pesanan tiap orang, lalu kirim ke WhatsApp.',
  'keuangan': 'Catat pemasukan dan pengeluaran, lihat grafik 7 hari.',
  'tugas': 'Tulis tugas, pilih tenggat dan jam, maka HP akan mengingatkan.',
  'habit': 'Centang setiap hari. Ketuk nama kebiasaan untuk kalender bulanan.',
  'qr': 'Scan kode, atau buat QR teks, WiFi, dan kontak.',
  'fotopdf': 'Pilih ukuran, tambah foto, urutkan dengan panah, lalu Buat PDF.',
  'nota': 'Isi nama toko, tambah barang, lalu Buat nota. Ikon jam untuk riwayat.',
  'surat': 'Pilih jenis surat, isi data, lalu Buat PDF. Kop surat boleh '
      'dikosongkan.',
  'scan': 'Foto dokumen, geser titik kuning untuk memotong, lalu Buat PDF.',
  'utang': 'Catat utang piutang dan tagih lewat WhatsApp.',
  'suara': 'Ketuk Mulai bicara. Hasilnya bisa diringkas AI atau disimpan.',
  'ai': 'Tanya jawab, ringkas, dan terjemah. Perlu internet, ada batas '
      'harian, dan jawabannya bisa salah.',
  'makalah': 'Isi data sampul, pilih desain, tulis atau minta bantuan AI per '
      'bagian. Periksa lagi sebelum dikumpulkan.',
  'cv': 'Isi data diri, pilih desain, lalu Buat CV.',
  'kartu': 'Pilih kartu nama atau undangan, pilih template, isi datanya.',
  'absensi': 'Centang yang hadir lalu simpan, supaya muncul di rekap per tanggal.',
  'kalkulator': 'Hitung biasa, zakat, diskon, cicilan, satuan, dan nilai.',
  'jadwal': 'Susun jadwal pelajaran atau kuliah per hari.',
  'belanja': 'Catat belanjaan dan centang yang sudah dibeli.',
  'proposal': 'Isi kegiatan dan anggaran (barang; jumlah; harga), lalu '
      'Buat PDF atau ekspor ke Word.',
  'pkl': 'Isi data PKL, daftar isi dan pengesahan dibuat otomatis.',
  'notulen': 'Isi agenda, pembahasan, dan keputusan rapat.',
  'kwitansi': 'Isi jumlah uang, terbilang dibuat otomatis.',
  'riwayat': 'Semua PDF yang pernah dibuat. Ketuk untuk membuka.',
  'rutin': 'Alarm yang berulang tiap hari, misalnya minum air atau obat. '
      'Atur suaranya di Pengaturan.',
};

void bukaBantuan(BuildContext context, Setelan setelan) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => Bantuan(setelan: setelan)),
  );
}

class Bantuan extends StatelessWidget {
  const Bantuan({super.key, required this.setelan});
  final Setelan setelan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final judul =
        tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800);
    Widget kartu(List<Widget> isi) => Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: isi,
            ),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Bantuan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
              child: Image.asset('assets/logo.png', width: 80, height: 80)),
          const SizedBox(height: 12),
          kartu([
            Text('Tentang SakuSerba', style: judul),
            const SizedBox(height: 8),
            const Text(
              'SakuSerba adalah aplikasi serbaguna untuk dokumen, usaha '
              'kecil, sekolah, dan keperluan harian dalam satu aplikasi. '
              'Dibuat oleh Muhammad Irwansyah Abdillah.',
            ),
            const SizedBox(height: 8),
            const Text(
              'Data tersimpan di HP ini. Rutinkan Backup di Pengaturan. '
              'Fitur AI, template huruf, dan update perlu internet.',
            ),
          ]),
          const SizedBox(height: 12),
          kartu([
            Text('Tips', style: judul),
            const SizedBox(height: 8),
            const Text('Ketuk bintang pada fitur favorit agar muncul di Aksi '
                'cepat (maksimal 6).'),
            const SizedBox(height: 6),
            const Text('Tombol bulat di kanan bawah membuka Asisten AI.'),
            const SizedBox(height: 6),
            const Text('Kalau alarm tidak berbunyi, izinkan notifikasi dan '
                'matikan penghemat baterai untuk SakuSerba.'),
          ]),
          const SizedBox(height: 16),
          Text('Fitur-fitur', style: judul),
          const SizedBox(height: 8),
          for (final id in setelan.urutan)
            Card(
              child: ExpansionTile(
                shape: const Border(),
                leading: Icon(daftarFitur[id]!.ikon,
                    color: tema.colorScheme.primary),
                title: Text(daftarFitur[id]!.judul),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(_cara[id] ?? daftarFitur[id]!.info)],
              ),
            ),
        ],
      ),
    );
  }
}
