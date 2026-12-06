import 'package:call_log/call_log.dart';
import 'package:flutter/material.dart';
import '../actions.dart';
import '../store.dart';

class CallLogScreen extends StatefulWidget {
  const CallLogScreen({super.key});
  @override
  State<CallLogScreen> createState() => _CallLogScreenState();
}

class _CallLogScreenState extends State<CallLogScreen> {
  List<CallLogEntry> entries = [];
  CallType? filter;

  @override
  void initState() {
    super.initState();
    CallLog.get().then((e) => setState(() => entries = e.toList()));
  }

  IconData icon(CallType? t) => switch (t) {
        CallType.incoming => Icons.call_received,
        CallType.outgoing => Icons.call_made,
        CallType.missed => Icons.call_missed,
        CallType.rejected => Icons.call_end,
        _ => Icons.call,
      };

  @override
  Widget build(BuildContext context) {
    final blocked = Store.blocked();
    final list = entries
        .where((e) => !blocked.contains(normalize(e.number ?? '')))
        .where((e) => filter == null || e.callType == filter)
        .toList();
    return Column(children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        child: Row(children: [
          for (final f in [null, CallType.incoming, CallType.outgoing, CallType.missed])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(switch (f) {
                  null => 'الكل',
                  CallType.incoming => 'واردة',
                  CallType.outgoing => 'صادرة',
                  _ => 'فائتة',
                }),
                selected: filter == f,
                onSelected: (_) => setState(() => filter = f),
              ),
            ),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final e = list[i];
            final d = DateTime.fromMillisecondsSinceEpoch(e.timestamp ?? 0);
            final n = normalize(e.number ?? '');
            return ListTile(
              leading: Icon(icon(e.callType), color: e.callType == CallType.missed ? Colors.red : null),
              title: Text(e.name?.isNotEmpty == true ? e.name! : (e.number ?? '')),
              subtitle: Text('${d.day}/${d.month} ${d.hour}:${d.minute.toString().padLeft(2, '0')} • ${e.duration ?? 0} ث'
                  '${Store.note(n).isNotEmpty ? '\n📝 ${Store.note(n)}' : ''}'),
              trailing: IconButton(icon: const Icon(Icons.call), onPressed: () => callNumber(e.number ?? '')),
            );
          },
        ),
      ),
    ]);
  }
}
