import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui_helpers.dart';
import 'auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controller = text field-ல் தட்டச்சு செய்ததை வாசிக்க/மாற்ற உதவும் (Kivy-ன் ids.username.text போல)
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _busy = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final auth = context.read<AuthProvider>(); // read = மாற்றங்களைக் "கேட்காமல்" object-ஐ மட்டும் எடு
    setState(() => _busy = true);
    final ok = await auth.login(_username.text, _password.text);
    if (!mounted) return; // await-க்குப் பிறகு screen இன்னும் இருக்கிறதா?
    setState(() => _busy = false);
    if (!ok) {
      showSnack(context, 'Invalid username or password');
    }
    // வெற்றி என்றால் app.dart-ன் Consumer தானாகவே HomeShell-க்கு மாற்றும்
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        // மேலிருந்து கீழ் gradient பின்னணி
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [scheme.primary, scheme.primaryContainer],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.badge_rounded, size: 72, color: scheme.onPrimary),
                  const SizedBox(height: 8),
                  Text('Employee Attendance',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Admin Login', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _username,
                            textInputAction: TextInputAction.next, // Enter = அடுத்த field
                            decoration: fieldDecoration('Username', icon: Icons.person_outline),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _password,
                            obscureText: _hidePassword,
                            onSubmitted: (_) => _login(),
                            decoration: fieldDecoration(
                              'Password',
                              icon: Icons.lock_outline,
                              suffix: IconButton(
                                icon: Icon(_hidePassword ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          FilledButton(
                            onPressed: _busy ? null : _login, // busy-யாக இருந்தால் button முடக்கம்
                            child: _busy
                                ? const SizedBox(
                                    height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                                : const Text('LOGIN'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
