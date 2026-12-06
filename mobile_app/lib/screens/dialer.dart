import 'package:flutter/material.dart';
import '../actions.dart';

class DialerScreen extends StatefulWidget {
  const DialerScreen({super.key});
  @override
  State<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends State<DialerScreen> {
  String number = '';
  static const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '*', '0', '#'];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(children: [
        const Spacer(),
        Text(number.isEmpty ? 'أدخل رقماً' : number,
            style: const TextStyle(fontSize: 34, letterSpacing: 2)),
        const SizedBox(height: 24),
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: 3,
          padding: const EdgeInsets.symmetric(horizontal: 40),
          children: [
            for (final k in keys)
              Padding(
                padding: const EdgeInsets.all(8),
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(shape: const CircleBorder()),
                  onPressed: () => setState(() => number += k),
                  onLongPress: k == '0' ? () => setState(() => number += '+') : null,
                  child: Text(k, style: const TextStyle(fontSize: 26)),
                ),
              ),
          ],
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          IconButton(icon: const Icon(Icons.message), onPressed: number.isEmpty ? null : () => smsNumber(number)),
          FloatingActionButton.large(
            backgroundColor: Colors.green,
            onPressed: number.isEmpty ? null : () => callNumber(number),
            child: const Icon(Icons.call, size: 36),
          ),
          IconButton(
            icon: const Icon(Icons.backspace_outlined),
            onPressed: () => setState(() => number = number.isEmpty ? '' : number.substring(0, number.length - 1)),
            onLongPress: () => setState(() => number = ''),
          ),
        ]),
        TextButton.icon(
          icon: const Icon(Icons.chat),
          label: const Text('مراسلة واتساب بدون حفظ الرقم'),
          onPressed: number.isEmpty ? null : () => whatsapp(number),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
