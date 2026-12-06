import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  String _role = 'user';
  String _name = 'ပျားမွေးမြူသူ';
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadProfile(); }

  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final row = await Supabase.instance.client.from('profiles').select('full_name, role, status').eq('id', user.id).maybeSingle();
      if (row != null && mounted) {
        if (row['status'] == 'suspended' || row['status'] == 'banned') {
          await Supabase.instance.client.auth.signOut();
          return;
        }
        setState(() { _name = (row['full_name'] as String?)?.trim().isNotEmpty == true ? row['full_name'] as String : _name; _role = row['role'] as String? ?? 'user'; });
      }
    } catch (_) { /* Profile table may not be deployed yet. */ }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(),
      const _InfoPage(title: 'ပျားရည်ဈေးနှုန်း', subtitle: 'ဒေသအလိုက် ပျားရည်ဈေးနှုန်းများကို မကြာမီ ပြသပါမည်။', icon: Icons.show_chart),
      const _InfoPage(title: 'ဗီဒီယိုနှင့် သင်ခန်းစာ', subtitle: 'ပျားမွေးမြူရေး ဗီဒီယိုများကို မကြာမီ ထည့်သွင်းပါမည်။', icon: Icons.play_circle_outline),
      const _InfoPage(title: 'ဈေးကွက်', subtitle: 'ပျားရည်နှင့် ပျားမွေးမြူရေးပစ္စည်းများ ရောင်းဝယ်ရန်။', icon: Icons.storefront),
      _profile(),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('မြန်မာ့ပျား'), actions: [if (_role == 'super_admin' || _role == 'admin') IconButton(tooltip: 'Admin', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage())), icon: const Icon(Icons.admin_panel_settings)), IconButton(onPressed: () async => Supabase.instance.client.auth.signOut(), icon: const Icon(Icons.logout))]),
      body: _loading ? const Center(child: CircularProgressIndicator()) : pages[_index],
      bottomNavigationBar: NavigationBar(selectedIndex: _index, onDestinationSelected: (i) => setState(() => _index = i), destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), label: 'ပင်မ'), NavigationDestination(icon: Icon(Icons.trending_up), label: 'ဈေးနှုန်း'), NavigationDestination(icon: Icon(Icons.video_library_outlined), label: 'ဗီဒီယို'), NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'ဈေးကွက်'), NavigationDestination(icon: Icon(Icons.person_outline), label: 'အကောင့်')]),
    );
  }

  Widget _home() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFF24583C), borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('မင်္ဂလာပါ 🐝', style: TextStyle(color: Colors.white70)), Text(_name, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('ပျားမွေးမြူရေးနှင့် ပျားရည်ဈေးကွက်ကို တစ်နေရာတည်းမှာ လေ့လာလိုက်ပါ။', style: TextStyle(color: Colors.white))]),
    const SizedBox(height: 18),
    const Text('ဝန်ဆောင်မှုများ', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.22, children: const [
      _FeatureTile(icon: Icons.menu_book, title: 'ပျားမွေးမြူရေး', subtitle: 'နည်းပညာနှင့် သင်ခန်းစာ'),
      _FeatureTile(icon: Icons.show_chart, title: 'ပျားရည်ဈေး', subtitle: 'ဒေသအလိုက် ဈေးနှုန်း'),
      _FeatureTile(icon: Icons.video_library, title: 'ဗီဒီယို', subtitle: 'သင်ခန်းစာများ'),
      _FeatureTile(icon: Icons.store, title: 'ဈေးကွက်', subtitle: 'ဝယ်ယူရောင်းချခြင်း'),
      _FeatureTile(icon: Icons.local_florist, title: 'ပန်းပြက္ခဒိန်', subtitle: 'ပန်းပွင့်ရာသီ'),
      _FeatureTile(icon: Icons.groups, title: 'အသိုင်းအဝိုင်း', subtitle: 'ပျားမွေးမြူသူများ'),
    ]),
    const SizedBox(height: 16), const Text('မှတ်ချက် - ဤ Version သည် အခြေခံတည်ဆောက်မှုဖြစ်ပြီး ဈေးနှုန်းနှင့် ဗီဒီယိုအချက်အလက်များကို Admin ထည့်သွင်းပြီးမှ ပြသပါမည်။', style: TextStyle(color: Colors.black54, fontSize: 12)),
  ]);

  Widget _profile() => FutureBuilder<Map<String, dynamic>?>(future: Supabase.instance.client.from('profiles').select().eq('id', Supabase.instance.client.auth.currentUser!.id).maybeSingle(), builder: (context, snapshot) {
    final phone = Supabase.instance.client.auth.currentUser?.phone ?? '';
    return ListView(padding: const EdgeInsets.all(20), children: [const CircleAvatar(radius: 38, child: Icon(Icons.person, size: 42)), const SizedBox(height: 12), Text(_name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), Text(phone, textAlign: TextAlign.center), const SizedBox(height: 20), Card(child: ListTile(leading: const Icon(Icons.verified_user), title: const Text('အကောင့်အမျိုးအစား'), subtitle: Text(_role))), Card(child: ListTile(leading: const Icon(Icons.info_outline), title: const Text('အကောင့်အချက်အလက်'), subtitle: Text(snapshot.hasError ? 'Profile ကို မဖတ်နိုင်သေးပါ' : 'မြန်မာ့ပျား အသုံးပြုသူ')))]);
  });
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon; final String title; final String subtitle;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 30, color: const Color(0xFF24583C)), const SizedBox(height: 9), Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54))])));
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.title, required this.subtitle, required this.icon});
  final String title, subtitle; final IconData icon;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 64, color: const Color(0xFF24583C)), const SizedBox(height: 16), Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(subtitle, textAlign: TextAlign.center)])));
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Admin Control Panel')), body: ListView(padding: const EdgeInsets.all(16), children: const [Text('စီမံခန့်ခွဲမှု', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 12), _AdminTile(icon: Icons.people, title: 'အသုံးပြုသူများ', detail: 'အကောင့်များ စစ်ဆေးခြင်းနှင့် စီမံခြင်း'), _AdminTile(icon: Icons.price_change, title: 'ပျားရည်ဈေးနှုန်း', detail: 'ဈေးနှုန်းမှတ်တမ်းများ ထည့်သွင်းခြင်း'), _AdminTile(icon: Icons.video_library, title: 'ဗီဒီယိုများ', detail: 'ဗီဒီယိုများ အတည်ပြုခြင်း'), _AdminTile(icon: Icons.settings, title: 'App Settings', detail: 'အက်ပ်အပြင်အဆင်နှင့် ကြေညာချက်များ'), Text('Admin လုပ်ဆောင်ချက်များကို Database policy နှင့် ချိတ်ဆက်ပြီးမှ အသက်ဝင်စေမည်။', style: TextStyle(color: Colors.black54, fontSize: 12))]));
}
class _AdminTile extends StatelessWidget {
  const _AdminTile({required this.icon, required this.title, required this.detail});
  final IconData icon; final String title, detail;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(leading: Icon(icon, color: const Color(0xFF24583C)), title: Text(title), subtitle: Text(detail), trailing: const Icon(Icons.chevron_right)));
}
