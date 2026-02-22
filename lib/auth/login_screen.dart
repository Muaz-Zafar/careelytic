import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/primary_button.dart';
import '../../auth/auth_controller.dart';
import '../../auth/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  late final AuthController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = AuthController(AuthService());
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [cs.primary.withOpacity(.10), Colors.white, cs.secondary.withOpacity(.06)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    height: 44,
                                    width: 44,
                                    decoration: BoxDecoration(
                                      color: cs.primary.withOpacity(.12),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(Icons.lock_outline_rounded, color: cs.primary),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      "Welcome back",
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Text("Login to continue to CareerLytics"),
                              const SizedBox(height: 18),

                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  final t = (v ?? "").trim();
                                  if (t.isEmpty) return "Email required";
                                  if (!t.contains("@")) return "Enter a valid email";
                                  return null;
                                },
                                decoration: const InputDecoration(
                                  labelText: "Email",
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _pass,
                                obscureText: true,
                                validator: (v) {
                                  if ((v ?? "").length < 6) return "Min 6 characters";
                                  return null;
                                },
                                decoration: const InputDecoration(
                                  labelText: "Password",
                                  prefixIcon: Icon(Icons.password_rounded),
                                ),
                              ),
                              const SizedBox(height: 12),

                              if (_controller.error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(_controller.error!, style: const TextStyle(color: Colors.red)),
                                ),

                              PrimaryButton(
                                text: "Login",
                                loading: _controller.loading,
                                onTap: () async {
                                  if (!_formKey.currentState!.validate()) return;
                                  final ok = await _controller.login(_email.text, _pass.text);
                                  if (ok && mounted) context.go('/upload');
                                },
                              ),

                              const SizedBox(height: 8),

                              TextButton(
                                onPressed: () => context.go('/register'),
                                child: const Text("Create new account"),
                              ),
                              TextButton(
                                onPressed: () => context.go('/welcome'),
                                child: const Text("Back to Welcome"),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
