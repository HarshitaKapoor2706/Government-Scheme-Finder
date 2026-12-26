import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../utils/json_utils.dart';
import '../widgets/common_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool registering = false, busy = false, hide = true;
  String? error;

  @override
  void dispose() {
    name.dispose(); email.dispose(); password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!(form.currentState?.validate() ?? false)) return;
    setState(() { busy = true; error = null; });
    try {
      if (registering) {
        await ApiService.instance.register(name.text.trim(), email.text.trim(), password.text);
        if (!mounted) return;
        setState(() { registering = false; password.clear(); });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created. Please sign in.')),
        );
      } else {
        await ApiService.instance.login(email.text.trim(), password.text);
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(26),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Form(key: form, child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: Alignment.centerLeft, child: Container(
              width: 68, height: 68,
              decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.account_balance_outlined, color: Colors.white, size: 38),
            )),
            const SizedBox(height: 24),
            const Text('Scheme Finder', style: TextStyle(
              fontSize: 34, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 6),
            const Text('Discover government schemes and find opportunities relevant to you.',
              style: TextStyle(fontSize: 16, color: Colors.black54)),
            const SizedBox(height: 32),
            Text(registering ? 'Create your account' : 'Welcome back',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            if (registering) ...[
              TextFormField(controller: name, enabled: !busy,
                decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline)),
                validator: (v) => str(v).isEmpty ? 'Enter your name' : null),
              const SizedBox(height: 12),
            ],
            TextFormField(controller: email, enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
              validator: (v) => !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(str(v))
                  ? 'Enter a valid email' : null),
            const SizedBox(height: 12),
            TextFormField(controller: password, enabled: !busy, obscureText: hide,
              autofillHints: [registering ? AutofillHints.newPassword : AutofillHints.password],
              decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(onPressed: () => setState(() => hide = !hide),
                  icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter password';
                if (registering && (v.length < 8 || utf8.encode(v).length > 72)) {
                  return 'Use at least 8 characters and at most 72 UTF-8 bytes';
                }
                return null;
              }),
            const SizedBox(height: 18),
            if (error != null) ErrorPanel(message: error!),
            FilledButton(onPressed: busy ? null : submit,
              child: busy ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(registering ? 'Create account' : 'Sign in')),
            TextButton(onPressed: busy ? null : () => setState(() {
              registering = !registering; error = null; password.clear();
            }), child: Text(registering ? 'Already registered? Sign in' : 'New here? Create account')),
            const SizedBox(height: 12),
            const Text('Independent project • Not an official government service',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        )),
      ),
    ))),
  );
}
