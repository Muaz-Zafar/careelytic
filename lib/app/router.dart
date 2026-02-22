import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../resume/resume_upload_screen.dart';
import '../features/onboarding/welcome_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/welcome',
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;

    final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';
    final isWelcome = state.matchedLocation == '/welcome';

    // welcome always accessible
    if (isWelcome) return null;

    // if not logged in, allow login/register + welcome + upload (optional)
    // If you want upload to require login, uncomment the strict behavior below.
    if (user == null && !isAuthRoute) {
      // allow upload without login? -> return null; else force login:
      // return '/login';
      return null;
    }

    // if logged in and trying to go login/register -> send to upload
    if (user != null && isAuthRoute) return '/upload';

    return null;
  },
  routes: [
    GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(path: '/upload', builder: (_, __) => const ResumeUploadScreen()),
  ],
);
