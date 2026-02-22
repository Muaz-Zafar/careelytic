// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import '../../core/widgets/primary_button.dart';
// import '../../services/firebase_auth_service.dart';
// import '../../services/firestore_service.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/primary_button.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/firestore_service.dart';


class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // ✅ Firebase services
  final _auth = FirebaseAuthService();
  final _fs = FirestoreService();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _auth.register(_email.text.trim(), _pass.text.trim());

      // ✅ Create user profile document in Firestore
      await _fs.ensureUserProfile();

      if (mounted) context.go('/upload');
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst("Exception:", "").trim();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              cs.primary.withOpacity(.10),
              Colors.white,
              cs.secondary.withOpacity(.06),
            ],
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
                child: Card(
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
                                child: Icon(
                                  Icons.person_add_alt_1_rounded,
                                  color: cs.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  "Create account",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            "Join CareerLytics to get smart job recommendations.",
                          ),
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

                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                _error!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),

                          PrimaryButton(
                            text: "Create Account",
                            loading: _loading,
                            onTap: _handleRegister,
                          ),

                          const SizedBox(height: 8),

                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: const Text("Already have an account? Login"),
                          ),
                          TextButton(
                            onPressed: () => context.go('/welcome'),
                            child: const Text("Back to Welcome"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
