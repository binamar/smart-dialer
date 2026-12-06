import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'store.dart';
import 'screens/dialer.dart';
import 'screens/contacts.dart';
import 'screens/call_log.dart';
import 'screens/stats.dart';
import 'screens/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.init();
  runApp(const SmartDialerApp());
}

class SmartDialerApp extends StatelessWidget {
  const SmartDialerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Smart Dialer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xFF00C2A8),
        ),
        builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int i = 0;
  bool ready = false;

  @override
  void initState() {
    super.initState();
    [Permission.contacts, Permission.phone].request().then((_) => setState(() => ready = true));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DialerScreen(),
      const ContactsScreen(),
      const CallLogScreen(),
      const StatsScreen(),
      const RemindersScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: ready ? pages[i] : const Center(child: CircularProgressIndicator())),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dialpad), label: 'الاتصال'),
          NavigationDestination(icon: Icon(Icons.people), label: 'جهات الاتصال'),
          NavigationDestination(icon: Icon(Icons.history), label: 'السجل'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'إحصائيات'),
          NavigationDestination(icon: Icon(Icons.alarm), label: 'تذكيرات'),
        ],
      ),
    );
  }
}
