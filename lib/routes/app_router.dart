import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/resume/screens/resume_list_screen.dart';
import '../features/resume/screens/resume_form_screen.dart';
import '../features/resume/screens/resume_preview_screen.dart';
import '../features/applications/screens/application_list_screen.dart';
import '../features/applications/screens/application_form_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/search/screens/search_screen.dart';

class AppRouter {
  static final GoRouter router = _buildGoRouter();

  /// Factory so _PhoneApp can get a fresh router instance.
  static GoRouter buildRouter() => _buildGoRouter();

  static GoRouter _buildGoRouter() => GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      // Splash
      GoRoute(
        path: '/',
        builder: (_, __) => const SplashScreen(),
      ),

      // Auth
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),

      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/resumes',
            builder: (_, __) => const ResumeListScreen(),
          ),
          GoRoute(
            path: '/applications',
            builder: (_, __) => const ApplicationListScreen(),
          ),
        ],
      ),

      // Resume routes (outside shell for full screen)
      GoRoute(
        path: '/resume/new',
        builder: (_, __) => const ResumeFormScreen(),
      ),
      GoRoute(
        path: '/resume/edit/:id',
        builder: (_, state) =>
            ResumeFormScreen(resumeId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/resume/preview/:id',
        builder: (_, state) =>
            ResumePreviewScreen(resumeId: state.pathParameters['id']!),
      ),

      // Application routes
      GoRoute(
        path: '/application/new',
        builder: (_, __) => const ApplicationFormScreen(),
      ),
      GoRoute(
        path: '/application/edit/:id',
        builder: (_, state) =>
            ApplicationFormScreen(applicationId: state.pathParameters['id']),
      ),

      // Search
      GoRoute(
        path: '/search',
        builder: (_, __) => const SearchScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MainShell extends StatelessWidget {
  final Widget child;

  const _MainShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    int currentIndex = 0;
    if (location.startsWith('/resumes')) currentIndex = 1;
    if (location.startsWith('/applications')) currentIndex = 2;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (idx) {
          switch (idx) {
            case 0:
              context.go('/dashboard');
              break;
            case 1:
              context.go('/resumes');
              break;
            case 2:
              context.go('/applications');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Resumes',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'Applications',
          ),
        ],
      ),
    );
  }
}
