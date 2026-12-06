import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Local storage for the app's extra features: private notes, tags,
/// favorites, blocked numbers and scheduled call reminders.
class Store {
  static late SharedPreferences _p;
  static Future<void> init() async => _p = await SharedPreferences.getInstance();

  static Map<String, String> _map(String k) =>
      Map<String, String>.from(jsonDecode(_p.getString(k) ?? '{}'));
  static Future<void> _save(String k, Map<String, String> m) => _p.setString(k, jsonEncode(m));

  static String note(String phone) => _map('notes')[phone] ?? '';
  static Future<void> setNote(String phone, String v) async {
    final m = _map('notes')..[phone] = v;
    await _save('notes', m);
  }

  static String tag(String phone) => _map('tags')[phone] ?? '';
  static Future<void> setTag(String phone, String v) async {
    final m = _map('tags')..[phone] = v;
    await _save('tags', m);
  }

  static Set<String> _set(String k) => (_p.getStringList(k) ?? []).toSet();
  static bool isFav(String phone) => _set('favs').contains(phone);
  static Future<void> toggleFav(String phone) async {
    final s = _set('favs');
    s.contains(phone) ? s.remove(phone) : s.add(phone);
    await _p.setStringList('favs', s.toList());
  }

  static Set<String> blocked() => _set('blocked');
  static Future<void> toggleBlocked(String phone) async {
    final s = _set('blocked');
    s.contains(phone) ? s.remove(phone) : s.add(phone);
    await _p.setStringList('blocked', s.toList());
  }

  static List<Map<String, dynamic>> reminders() =>
      List<Map<String, dynamic>>.from(jsonDecode(_p.getString('reminders') ?? '[]'));
  static Future<void> saveReminders(List<Map<String, dynamic>> r) =>
      _p.setString('reminders', jsonEncode(r));
}

String normalize(String n) => n.replaceAll(RegExp(r'[^0-9+]'), '');
