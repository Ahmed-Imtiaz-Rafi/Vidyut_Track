import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:project_practice/screens/home_screen.dart';
import 'package:project_practice/screens/login_screen.dart';
import 'package:project_practice/screens/profile_screen.dart';
import 'package:project_practice/screens/registration_screen.dart';
import 'package:project_practice/screens/shell_screen.dart';
import 'package:project_practice/screens/splash_screen.dart';
import 'package:project_practice/screens/token_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthStateNotifier extends ChangeNotifier {
  SupabaseAuthStateNotifier() {
    Supabase.instance.client.auth.onAuthStateChange.listen(((data) {
      notifyListeners();
    }));
  }
}

final _authNotifier = SupabaseAuthStateNotifier();

bool _hasSplashFinished = false;

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  refreshListenable: _authNotifier,
  redirect: (context, state) {
    final session = Supabase.instance.client.auth.currentSession;
    final isLoggedIn = (session != null);

    final isLoggingIn = state.matchedLocation == '/login';
    final isRegistering = state.matchedLocation == '/registration';
    final isSplashing = state.matchedLocation == '/splash';

    if (!_hasSplashFinished) {
      return '/splash';
    }

    if (!isLoggedIn && !isLoggingIn && !isRegistering && !isSplashing) {
      return '/login';
    }

    if (isLoggedIn && (isLoggingIn || isRegistering)) {
      return '/';
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) {
        return SplashScreen(
          onInitializationComplete: () {
            _hasSplashFinished = true;
          },
        );
      },
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/registration',
      builder: (context, state) => const RegistrationScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ShellScreen(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/track',
              builder: (context, state) => const TokenScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
