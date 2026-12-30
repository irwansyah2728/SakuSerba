import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pratinjau.dart';
import 'simpan.dart';
import '../efek.dart';

class Habit extends StatefulWidget {
  const Habit({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Habit> createState() => _HabitState();
}

class _HabitState extends State<Habit> {
  final input = TextEditingController();
  late final data = bacaData(widget.prefs, 'habit');

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void simpan() => tulisData(widget.prefs, 'habit', data);

  void tambah() {
    final t = input.text.trim();
    if (t.isEmpty) return;
    setState(() => data.add({'n': t, 'h': <String>[]}));
    input.clear();
    simpan();
    centang(context);
  }

  int streak(List<String> h) {
    var i = h.contains(hari(mundur(0))) ? 0 : 1;
    var n = 0;
    while (h.contains(hari(mundur(i)))) {
      n++;
      i++;
    }
    return n;
  }

  void kalender(int i) {
    var bulan = DateTime(DateTime.now().year, DateTime.now().month);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (lembar, segar) {
          final h = List<String>.from(data[i]['h'] as List);
          final jumlahHari = DateTime(bulan.year, bulan.month + 1, 0).day;
          final kosong = bulan.weekday - 1;
          final awalan = hari(bulan).substring(0, 8);
          final kini = hari(mundur(0));
          final tercentang = h.where((t) => t.startsWith(awalan)).length;
          void pindah(int n) =>
              segar(() => bulan = DateTime(bulan.year, bulan.month + n));
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  Text(data[i]['n'] as String,
                      style: Theme.of(lembar).textTheme.titleLarge),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () => pindah(-1),
                      ),
                      Expanded(
                        child: Text(
                          '${namaBulan[bulan.month - 1]} ${bulan.year}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () => pindah(1),
                      ),
                    ],
                  ),
                  GridView.count(
                    crossAxisCount: 7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    children: [
                      for (final n in const [
                        'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min' //
                      ])
                        Center(child: Text(n)),
                      for (var k = 0; k < kosong; k++) const SizedBox(),
                      for (var d = 1; d <= jumlahHari; d++)
                        () {
                          final t =
                              '$awalan${d.toString().padLeft(2, '0')}';
                          final ada = h.contains(t);
                          final warna = Theme.of(lembar).colorScheme;
                          return InkWell(
                            customBorder: const CircleBorder(),
                            onTap: t.compareTo(kini) > 0
                                ? null
                                : () {
                                    ada ? h.remove(t) : h.add(t);
                                    setState(() => data[i]['h'] = h);
                                    simpan();
                                    segar(() {});
                                  },
                            child: CircleAvatar(
                              backgroundColor:
                                  ada ? warna.primary : Colors.transparent,
                              child: Text(
                                '$d',
                                style: TextStyle(
                                  color: ada
                                      ? warna.onPrimary
                                      : t.compareTo(kini) > 0
                                          ? warna.outline
                                          : warna.onSurface,
                                ),
                              ),
                            ),
                          );
                        }(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Bulan ini: $tercentang dari $jumlahHari hari'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget kartu(int i) {
    final h = List<String>.from(data[i]['h'] as List);
    final kini = hari(mundur(0));
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: h.contains(kini),
          onChanged: (_) {
            h.contains(kini) ? h.remove(kini) : h.add(kini);
            setState(() => data[i]['h'] = h);
            simpan();
          },
        ),
        title: Text(data[i]['n'] as String),
        subtitle: Text('Beruntun ${streak(h)} hari - ketuk untuk kalender'),
        onTap: () => kalender(i),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () {
            final lama = data[i];
            setState(() => data.removeAt(i));
            simpan();
            tawarkanUrung(context, () {
              if (!mounted) return;
              setState(() => data.insert(i.clamp(0, data.length), lama));
              simpan();
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habit')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: input,
            onSubmitted: (_) => tambah(),
            decoration: InputDecoration(
              hintText: 'Kebiasaan baru',
              suffixIcon: IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: tambah,
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < data.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: kartu(i),
            ),
        ],
      ),
    );
  }
}
