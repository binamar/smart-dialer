import 'package:flutter/material.dart';
import '../actions.dart';
import '../store.dart';

/// Scheduled "call this person later" list, sorted by time.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});
  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  List<Map<String, dynamic>> r = Store.reminders();

  Future<void> add() async {
    final num = TextEditingController();
    final why = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تذكير باتصال'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: num, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'الرقم')),
          TextField(controller: why, decoration: const InputDecoration(labelText: 'السبب')),
        ]),
        actions: [FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('التالي'))],
      ),
    );
    if (ok != true || !mounted) return;
    final d = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime(2100), initialDate: DateTime.now());
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t == null) return;
    final at = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    r.add({'n': num.text, 'w': why.text, 'at': at.millisecondsSinceEpoch});
    r.sort((a, b) => (a['at'] as int).compareTo(b['at'] as int));
    await Store.saveReminders(r);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return Scaffold(
      floatingActionButton: FloatingActionButton(onPressed: add, child: const Icon(Icons.add_alarm)),
      body: r.isEmpty
          ? const Center(child: Text('لا توجد تذكيرات بعد'))
          : ListView(children: [
              for (final x in r)
                Dismissible(
                  key: ValueKey(x),
                  onDismissed: (_) {
                    r.remove(x);
                    Store.saveReminders(r);
                  },
                  child: ListTile(
                    leading: Icon(Icons.alarm, color: (x['at'] as int) < now ? Colors.red : null),
                    title: Text('${x['n']} — ${x['w']}'),
                    subtitle: Text(DateTime.fromMillisecondsSinceEpoch(x['at'] as int).toString().substring(0, 16)),
                    trailing: IconButton(icon: const Icon(Icons.call), onPressed: () => callNumber(x['n'] as String)),
                  ),
                ),
            ]),
    );
  }
}
