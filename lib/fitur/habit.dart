import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
        subtitle: Text('Beruntun ${streak(h)} hari'),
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
