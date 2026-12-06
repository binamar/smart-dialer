import 'package:call_log/call_log.dart';
import 'package:flutter/material.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  List<CallLogEntry> e = [];
  @override
  void initState() {
    super.initState();
    CallLog.get().then((v) => setState(() => e = v.toList()));
  }

  @override
  Widget build(BuildContext context) {
    int count(CallType t) => e.where((x) => x.callType == t).length;
    final total = e.fold<int>(0, (s, x) => s + (x.duration ?? 0));
    final per = <String, int>{};
    for (final x in e) {
      final k = x.name?.isNotEmpty == true ? x.name! : (x.number ?? '?');
      per[k] = (per[k] ?? 0) + (x.duration ?? 0);
    }
    final top = per.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final hours = List.filled(24, 0);
    for (final x in e) {
      hours[DateTime.fromMillisecondsSinceEpoch(x.timestamp ?? 0).hour]++;
    }
    final maxH = hours.reduce((a, b) => a > b ? a : b).clamp(1, 1 << 30);

    Widget card(String t, String v, IconData i) => Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [Icon(i), Text(v, style: const TextStyle(fontSize: 22)), Text(t)]),
            ),
          ),
        );

    return ListView(padding: const EdgeInsets.all(12), children: [
      Row(children: [
        card('واردة', '${count(CallType.incoming)}', Icons.call_received),
        card('صادرة', '${count(CallType.outgoing)}', Icons.call_made),
        card('فائتة', '${count(CallType.missed)}', Icons.call_missed),
      ]),
      Card(child: ListTile(leading: const Icon(Icons.timer), title: const Text('إجمالي وقت المكالمات'), trailing: Text('${total ~/ 60} دقيقة'))),
      const Padding(padding: EdgeInsets.all(8), child: Text('أكثر الأوقات نشاطاً', style: TextStyle(fontSize: 18))),
      SizedBox(
        height: 120,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var h = 0; h < 24; h++)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  height: 110 * hours[h] / maxH + 2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
          ]),
        ),
      ),
      const Padding(padding: EdgeInsets.all(8), child: Text('أكثر من تتحدث معهم', style: TextStyle(fontSize: 18))),
      for (final t in top.take(10))
        ListTile(leading: const Icon(Icons.person), title: Text(t.key), trailing: Text('${t.value ~/ 60} د')),
    ]);
  }
}
