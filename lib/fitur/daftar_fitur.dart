import 'package:flutter/material.dart';
import '../setelan.dart';
import 'ai.dart';
import 'catatan.dart';
import 'foto_pdf.dart';
import 'habit.dart';
import 'keuangan.dart';
import 'patungan.dart';
import 'qr.dart';
import 'sertifikat.dart';
import 'spin.dart';
import 'tugas.dart';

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
    (_) => const Sertifikat(),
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
    (_) => const KodeQr(),
  ),
  'fotopdf': Fitur(
    'Foto ke PDF',
    'Gabung banyak foto',
    Icons.picture_as_pdf_rounded,
    (_) => const FotoPdf(),
  ),
};

/// Mencegah halaman terbuka dua kali kalau diketuk cepat.
void bukaFitur(BuildContext context, Setelan setelan, String id) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => daftarFitur[id]!.halaman(setelan),
    ),
  );
}
