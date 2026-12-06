import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import '../actions.dart';
import '../store.dart';

class ContactDetail extends StatefulWidget {
  final Contact contact;
  const ContactDetail({super.key, required this.contact});
  @override
  State<ContactDetail> createState() => _ContactDetailState();
}

class _ContactDetailState extends State<ContactDetail> {
  late final String phone =
      widget.contact.phones.isEmpty ? '' : normalize(widget.contact.phones.first.number);
  late final note = TextEditingController(text: Store.note(phone));
  late final tag = TextEditingController(text: Store.tag(phone));

  @override
  Widget build(BuildContext context) {
    final blocked = Store.blocked().contains(phone);
    return Scaffold(
      appBar: AppBar(title: Text(widget.contact.displayName), actions: [
        IconButton(
          icon: Icon(Store.isFav(phone) ? Icons.star : Icons.star_border),
          onPressed: () async {
            await Store.toggleFav(phone);
            setState(() {});
          },
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final p in widget.contact.phones)
          ListTile(leading: const Icon(Icons.phone), title: Text(p.number), subtitle: Text(p.label.name)),
        Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
          FilledButton.icon(onPressed: () => callNumber(phone), icon: const Icon(Icons.call), label: const Text('اتصال')),
          OutlinedButton.icon(onPressed: () => smsNumber(phone), icon: const Icon(Icons.sms), label: const Text('رسالة')),
          OutlinedButton.icon(onPressed: () => whatsapp(phone), icon: const Icon(Icons.chat), label: const Text('واتساب')),
          OutlinedButton.icon(onPressed: () => telegram(phone), icon: const Icon(Icons.send), label: const Text('تيليجرام')),
        ]),
        const SizedBox(height: 24),
        TextField(
          controller: tag,
          decoration: const InputDecoration(labelText: 'تصنيف (عمل، عائلة، عملاء...)', border: OutlineInputBorder()),
          onChanged: (v) => Store.setTag(phone, v.trim()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: note,
          maxLines: 5,
          decoration: const InputDecoration(labelText: 'ملاحظات خاصة', border: OutlineInputBorder()),
          onChanged: (v) => Store.setNote(phone, v),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('إخفاء من السجل (قائمة الحظر)'),
          value: blocked,
          onChanged: (_) async {
            await Store.toggleBlocked(phone);
            setState(() {});
          },
        ),
      ]),
    );
  }
}
