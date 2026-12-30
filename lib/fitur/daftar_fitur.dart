import 'package:flutter/material.dart';
import '../setelan.dart';
import 'rutin.dart';
import 'belanja.dart';
import 'jadwal.dart';
import 'kalkulator.dart';
import 'absensi.dart';
import 'dokumen.dart';
import 'riwayat.dart';
import 'kartu.dart';
import 'cv.dart';
import 'makalah.dart';
import 'ai.dart';
import 'catatan.dart';
import 'foto_pdf.dart';
import 'habit.dart';
import 'keuangan.dart';
import 'nota.dart';
import 'patungan.dart';
import 'qr.dart';
import 'scan.dart';
import 'sertifikat.dart';
import 'spin.dart';
import 'suara.dart';
import 'surat.dart';
import 'tugas.dart';
import 'utang.dart';

class Fitur {
  const Fitur(this.judul, this.info, this.ikon, this.halaman);
  final String judul;
  final String info;
  final IconData ikon;
  final Widget Function(Setelan) halaman;
}

final daftarFitur = <String, Fitur>{
  'ai': Fitur(
    'Asisten AI',
    'Tanya, ringkas, terjemah',
    Icons.auto_awesome_rounded,
    (s) => AsistenAi(prefs: s.prefs),
  ),
  'sertifikat': Fitur(
    'Sertifikat',
    'Buat PDF massal',
    Icons.workspace_premium_rounded,
    (s) => Sertifikat(prefs: s.prefs),
  ),
  'catatan': Fitur(
    'Catatan',
    'Simpan ide dan tugas',
    Icons.sticky_note_2_rounded,
    (s) => Catatan(prefs: s.prefs),
  ),
  'spin': Fitur(
    'Spin Makan',
    'Bingung? Putar saja',
    Icons.casino_rounded,
    (_) => const SpinMakan(),
  ),
  'patungan': Fitur(
    'Patungan',
    'Bagi tagihan rata',
    Icons.groups_rounded,
    (_) => const Patungan(),
  ),
  'keuangan': Fitur(
    'Keuangan',
    'Saldo dan grafik',
    Icons.account_balance_wallet_rounded,
    (s) => Keuangan(prefs: s.prefs),
  ),
  'tugas': Fitur(
    'Tugas',
    'Daftar dan tenggat',
    Icons.task_alt_rounded,
    (s) => Tugas(prefs: s.prefs),
  ),
  'habit': Fitur(
    'Habit',
    'Centang harian',
    Icons.local_fire_department_rounded,
    (s) => Habit(prefs: s.prefs),
  ),
  'qr': Fitur(
    'Kode QR',
    'Scan dan buat',
    Icons.qr_code_rounded,
    (s) => KodeQr(prefs: s.prefs),
  ),
  'fotopdf': Fitur(
    'Foto ke PDF',
    'Gabung banyak foto',
    Icons.picture_as_pdf_rounded,
    (_) => const FotoPdf(),
  ),
  'nota': Fitur(
    'Nota',
    'Kwitansi PDF',
    Icons.receipt_long_rounded,
    (s) => Nota(prefs: s.prefs),
  ),
  'surat': Fitur(
    'Surat Otomatis',
    'Izin, lamaran, kuasa',
    Icons.mail_rounded,
    (s) => Surat(prefs: s.prefs),
  ),
  'scan': Fitur(
    'Scan Dokumen',
    'Foto jadi PDF rapi',
    Icons.document_scanner_rounded,
    (_) => const ScanDokumen(),
  ),
  'utang': Fitur(
    'Utang Piutang',
    'Catat dan tagih',
    Icons.handshake_rounded,
    (s) => Utang(prefs: s.prefs),
  ),
  'suara': Fitur(
    'Suara ke Teks',
    'Dikte lalu ringkas',
    Icons.mic_rounded,
    (s) => SuaraTeks(prefs: s.prefs),
  ),
  'makalah': Fitur(
    'Makalah',
    'Sampul sampai pustaka',
    Icons.menu_book_rounded,
    (s) => Makalah(prefs: s.prefs),
  ),
  'cv': Fitur(
    'Pembuat CV',
    'CV rapi jadi PDF',
    Icons.badge_rounded,
    (s) => BuatCv(prefs: s.prefs),
  ),
  'kartu': Fitur(
    'Kartu & Undangan',
    'Cetak sendiri',
    Icons.contact_mail_rounded,
    (s) => KartuUndangan(prefs: s.prefs),
  ),
  'absensi': Fitur(
    'Absensi',
    'Hadir dan sertifikat',
    Icons.how_to_reg_rounded,
    (s) => Absensi(prefs: s.prefs),
  ),
  'kalkulator': Fitur(
    'Kalkulator',
    'Diskon, cicilan, IPK',
    Icons.calculate_rounded,
    (_) => const Kalkulator(),
  ),
  'jadwal': Fitur(
    'Jadwal',
    'Pelajaran dan kuliah',
    Icons.calendar_month_rounded,
    (s) => Jadwal(prefs: s.prefs),
  ),
  'belanja': Fitur(
    'Daftar Belanja',
    'Biar tidak lupa',
    Icons.shopping_cart_rounded,
    (s) => Belanja(prefs: s.prefs),
  ),
  'rutin': Fitur(
    'Pengingat Harian',
    'Minum air dan obat',
    Icons.alarm_rounded,
    (s) => Rutin(prefs: s.prefs),
  ),
  'proposal': Fitur(
    'Proposal',
    'Kegiatan dan anggaran',
    Icons.assignment_rounded,
    (s) => BuatDokumen(prefs: s.prefs, jenis: JenisDokumen.proposal),
  ),
  'pkl': Fitur(
    'Laporan PKL',
    'Sampul sampai penutup',
    Icons.school_rounded,
    (s) => BuatDokumen(prefs: s.prefs, jenis: JenisDokumen.pkl),
  ),
  'notulen': Fitur(
    'Notulen',
    'Catatan rapat',
    Icons.groups_3_rounded,
    (s) => BuatDokumen(prefs: s.prefs, jenis: JenisDokumen.notulen),
  ),
  'kwitansi': Fitur(
    'Kwitansi',
    'Otomatis terbilang',
    Icons.request_quote_rounded,
    (s) => BuatDokumen(prefs: s.prefs, jenis: JenisDokumen.kwitansi),
  ),
  'riwayat': Fitur(
    'Riwayat Dokumen',
    'PDF yang pernah dibuat',
    Icons.folder_copy_rounded,
    (_) => const RiwayatDokumen(),
  ),
};

/// Mencegah halaman terbuka dua kali kalau diketuk cepat.
void bukaFitur(BuildContext context, Setelan setelan, String id) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  final terakhir = setelan.prefs.getStringList('terakhir') ?? <String>[];
  setelan.prefs.setStringList(
      'terakhir', [id, ...terakhir.where((x) => x != id)].take(3).toList());
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => daftarFitur[id]!.halaman(setelan),
    ),
  ).then((_) => setelan.muatUlang());
}
