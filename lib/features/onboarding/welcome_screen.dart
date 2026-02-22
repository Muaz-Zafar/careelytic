import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/primary_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cs.primary.withOpacity(.12),
              Colors.white,
              cs.secondary.withOpacity(.08),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 120,
                      width: 120,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cs.primary.withOpacity(.12),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Icon(Icons.work_outline_rounded, size: 54, color: cs.primary),
                    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(.9, .9)),

                    const SizedBox(height: 20),

                    Text(
                      "CareerLytics",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: cs.primary),
                    ).animate().fadeIn(delay: 120.ms),

                    const SizedBox(height: 10),

                    const Text(
                      "Upload your resume and get smart job recommendations based on your skills.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, height: 1.4),
                    ).animate().fadeIn(delay: 220.ms),

                    const SizedBox(height: 24),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: const [
                            Icon(Icons.auto_awesome_rounded),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "AI Skill Matching • Clean UI • Works on Web & Android",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: .12, end: 0),

                    const SizedBox(height: 20),

                    PrimaryButton(
                      text: "Get Started",
                      icon: Icons.arrow_forward_rounded,
                      onTap: () => context.go('/upload'),
                    ).animate().fadeIn(delay: 380.ms).slideY(begin: .18, end: 0),

                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text("Already have an account? Login"),
                    ).animate().fadeIn(delay: 450.ms),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
