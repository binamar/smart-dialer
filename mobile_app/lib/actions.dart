import 'package:url_launcher/url_launcher.dart';

Future<void> callNumber(String n) => launchUrl(Uri(scheme: 'tel', path: n));
Future<void> smsNumber(String n) => launchUrl(Uri(scheme: 'smsto', path: n));
Future<void> whatsapp(String n) => launchUrl(
    Uri.parse('https://wa.me/${n.replaceAll(RegExp(r'[^0-9]'), '')}'),
    mode: LaunchMode.externalApplication);
Future<void> telegram(String n) => launchUrl(
    Uri.parse('https://t.me/${n.replaceAll(RegExp(r'[^0-9+]'), '')}'),
    mode: LaunchMode.externalApplication);
