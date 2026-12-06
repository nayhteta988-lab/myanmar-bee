import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final configured = supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
  if (configured) {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  }
  runApp(MyanmarBeeApp(backendConfigured: configured));
}

class MyanmarBeeApp extends StatelessWidget {
  const MyanmarBeeApp({super.key, required this.backendConfigured});
  final bool backendConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'မြန်မာ့ပျား',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF24583C)),
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF24583C), foregroundColor: Colors.white),
        cardTheme: CardThemeData(elevation: 0, color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
      ),
      home: !backendConfigured
          ? const SetupRequiredScreen()
          : StreamBuilder<AuthState>(
              stream: Supabase.instance.client.auth.onAuthStateChange,
              builder: (context, snapshot) {
                final session = Supabase.instance.client.auth.currentSession;
                return session == null ? const AuthScreen() : const HomeScreen();
              },
            ),
    );
  }
}

class SetupRequiredScreen extends StatelessWidget {
  const SetupRequiredScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.hive_outlined, size: 76, color: Color(0xFF24583C)),
      const SizedBox(height: 16),
      const Text('မြန်မာ့ပျား', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      const Text('App အခြေခံဖိုင်များ ပြင်ဆင်ပြီးပါပြီ။ အသုံးပြုရန် Supabase Server URL နှင့် Anon Key ချိတ်ဆက်ရန် လိုအပ်ပါသည်။', textAlign: TextAlign.center),
      const SizedBox(height: 16),
      const Text('တပ်ဆင်နည်းကို README_MY.md ဖိုင်တွင် ကြည့်ပါ။', style: TextStyle(fontWeight: FontWeight.w600)),
    ]))),
  );
}
