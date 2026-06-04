import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/courses/presentation/course_list_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../services/auth/auth_state_provider.dart';

final _routerRefreshProvider = Provider<Stream<AuthState?>>((ref) {
  return ref.watch(authStateProvider.stream);
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // auth 변경 시 GoRouter를 다시 만들지 않음 — 재생성되면 initialLocation으로
  // 돌아가 /home·/courses 등으로 이동이 막힌다.
  final refreshStream = ref.read(_routerRefreshProvider);

  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/courses',
        builder: (context, state) => const CourseListScreen(),
      ),
    ],
    refreshListenable: GoRouterRefreshStream(refreshStream),
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      final location = state.matchedLocation;

      if (authAsync.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      final isLoggedIn = authAsync.valueOrNull?.session != null;

      if (!isLoggedIn) {
        const authRoutes = {'/login', '/signup'};
        return authRoutes.contains(location) ? null : '/login';
      }

      if (location == '/login' || location == '/signup' || location == '/splash') {
        return '/home';
      }

      return null;
    },
  );

  ref.onDispose(router.dispose);
  return router;
});
