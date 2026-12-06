import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _identity = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _register = false;
  bool _useEmail = true;
  bool _busy = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _identity.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  String _normalisePhone(String value) {
    var p = value.replaceAll(RegExp(r'[^0-9+]'), '');
    if (p.startsWith('09')) p = '+959${p.substring(2)}';
    if (p.startsWith('959')) p = '+$p';
    return p;
  }

  Future<void> _submit() async {
    final identity = _identity.text.trim();
    final password = _password.text;
    final validIdentity = _useEmail
        ? RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(identity)
        : _normalisePhone(identity).length >= 9;
    if (!validIdentity || password.length < 8 || (_register && _name.text.trim().isEmpty)) {
      _message(_useEmail
          ? 'Gmail/Email လိပ်စာ၊ Password (အနည်းဆုံး ၈ လုံး)${_register ? ' နှင့် အမည်' : ''} ကို မှန်ကန်စွာ ဖြည့်ပါ။'
          : 'ဖုန်းနံပါတ်၊ Password (အနည်းဆုံး ၈ လုံး)${_register ? ' နှင့် အမည်' : ''} ကို မှန်ကန်စွာ ဖြည့်ပါ။');
      return;
    }
    setState(() => _busy = true);
    try {
      final auth = Supabase.instance.client.auth;
      final metadata = {'display_name': _name.text.trim()};
      if (_register) {
        if (_useEmail) {
          await auth.signUp(email: identity, password: password, data: metadata);
        } else {
          await auth.signUp(phone: _normalisePhone(identity), password: password, data: metadata);
        }
        if (mounted) _message('အကောင့်ဖွင့်ရန် အောင်မြင်ပါသည်။ Confirmation ပိတ်ထားပါက ချက်ချင်းဝင်နိုင်ပါမည်။');
      } else {
        if (_useEmail) {
          await auth.signInWithPassword(email: identity, password: password);
        } else {
          await auth.signInWithPassword(phone: _normalisePhone(identity), password: password);
        }
      }
    } on AuthException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('လုပ်ဆောင်မှု မအောင်မြင်ပါ။ Internet နှင့် Supabase Settings ကို စစ်ဆေးပါ။');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Icon(Icons.hive_outlined, size: 76, color: Color(0xFF24583C)),
      const SizedBox(height: 8),
      const Text('မြန်မာ့ပျား', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF24583C))),
      const SizedBox(height: 6),
      Text(_register ? 'အကောင့်အသစ်ဖွင့်ပါ' : 'ပျားလောကထဲ ပြန်လည်ဝင်ရောက်ပါ', textAlign: TextAlign.center),
      const SizedBox(height: 24),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('Gmail / Email'), icon: Icon(Icons.email_outlined)),
          ButtonSegment(value: false, label: Text('ဖုန်းနံပါတ်'), icon: Icon(Icons.phone_android)),
        ],
        selected: {_useEmail},
        onSelectionChanged: _busy ? null : (values) => setState(() => _useEmail = values.first),
      ),
      const SizedBox(height: 16),
      if (_register) ...[
        TextField(controller: _name, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'အမည်', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder())),
        const SizedBox(height: 14),
      ],
      TextField(
        controller: _identity,
        keyboardType: _useEmail ? TextInputType.emailAddress : TextInputType.phone,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(labelText: _useEmail ? 'Gmail / Email လိပ်စာ' : 'ဖုန်းနံပါတ် (09...)', prefixIcon: Icon(_useEmail ? Icons.email_outlined : Icons.phone_android), border: const OutlineInputBorder()),
      ),
      const SizedBox(height: 14),
      TextField(controller: _password, obscureText: _hidePassword, onSubmitted: (_) => _submit(), decoration: InputDecoration(labelText: 'Password (အနည်းဆုံး ၈ လုံး)', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => _hidePassword = !_hidePassword), icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off)), border: const OutlineInputBorder())),
      const SizedBox(height: 20),
      FilledButton(onPressed: _busy ? null : _submit, style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)), child: _busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_register ? 'အကောင့်ဖွင့်မယ်' : 'ဝင်မယ်')),
      TextButton(onPressed: _busy ? null : () => setState(() => _register = !_register), child: Text(_register ? 'အကောင့်ရှိပြီးသားလား။ Login ဝင်ရန်' : 'အကောင့်မရှိသေးဘူးလား။ အသစ်ဖွင့်ရန်')),
      const SizedBox(height: 8),
      const Text('ဖုန်းနံပါတ် သို့မဟုတ် Email နှင့် Password ဖြင့် အသုံးပြုနိုင်ပါသည်။ Password ကို မည်သူ့ကိုမျှ မမျှဝေပါနှင့်။', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
    ]))))),
  );
}
