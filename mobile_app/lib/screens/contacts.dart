import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import '../store.dart';
import 'contact_detail.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});
  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Contact> all = [];
  String q = '';
  String tagFilter = '';
  bool favOnly = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (!await FlutterContacts.requestPermission(readonly: false)) return;
    final c = await FlutterContacts.getContacts(withProperties: true, withPhoto: false);
    setState(() => all = c);
  }

  String phoneOf(Contact c) => c.phones.isEmpty ? '' : normalize(c.phones.first.number);

  Future<void> removeDuplicates() async {
    final seen = <String>{};
    final dups = <Contact>[];
    for (final c in all) {
      final p = phoneOf(c);
      if (p.isEmpty) continue;
      seen.contains(p) ? dups.add(c) : seen.add(p);
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('جهات مكررة'),
        content: Text('تم العثور على ${dups.length} جهة مكررة. حذفها؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
        ],
      ),
    );
    if (ok == true) {
      for (final d in dups) {
        await d.delete();
      }
      load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tags = {for (final c in all) Store.tag(phoneOf(c))}..remove('');
    final list = all.where((c) {
      final p = phoneOf(c);
      final text = '${c.displayName} $p ${Store.note(p)} ${Store.tag(p)}'.toLowerCase();
      return text.contains(q.toLowerCase()) &&
          (!favOnly || Store.isFav(p)) &&
          (tagFilter.isEmpty || Store.tag(p) == tagFilter);
    }).toList();

    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search), hintText: 'ابحث بالاسم أو الرقم أو الملاحظة', border: OutlineInputBorder()),
              onChanged: (v) => setState(() => q = v),
            ),
          ),
          IconButton(icon: Icon(favOnly ? Icons.star : Icons.star_border), onPressed: () => setState(() => favOnly = !favOnly)),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'dup' ? removeDuplicates() : load(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'dup', child: Text('إزالة المكرر')),
              PopupMenuItem(value: 'reload', child: Text('تحديث')),
            ],
          ),
        ]),
      ),
      if (tags.isNotEmpty)
        SizedBox(
          height: 44,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final t in ['', ...tags])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(t.isEmpty ? 'الكل' : t),
                  selected: tagFilter == t,
                  onSelected: (_) => setState(() => tagFilter = t),
                ),
              ),
          ]),
        ),
      Expanded(
        child: ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final c = list[i];
            final p = phoneOf(c);
            return ListTile(
              leading: CircleAvatar(child: Text(c.displayName.isEmpty ? '?' : c.displayName[0])),
              title: Text(c.displayName),
              subtitle: Text([p, Store.tag(p)].where((e) => e.isNotEmpty).join(' • ')),
              trailing: Store.isFav(p) ? const Icon(Icons.star, color: Colors.amber) : null,
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => ContactDetail(contact: c)));
                setState(() {});
              },
            );
          },
        ),
      ),
    ]);
  }
}
