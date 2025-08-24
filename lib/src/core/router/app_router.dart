import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawhub/src/features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/sightings/presentation/screens/add_sighting_screen.dart';
import '../../features/adoption/presentation/screens/animal_profile_screen.dart';
import '../../features/emergency/presentation/screens/report_emergency_screen.dart';
import '../../features/directory/presentation/screens/emergency_directory_screen.dart';

// Core widgets for the shell
import '../widgets/bottom_nav_bar.dart';

// Primary feature screens
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/feed/presentation/screens/feed_screen.dart';
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/adoption/presentation/screens/adoption_gallery_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../screens/splash_screen.dart';

Widget _shellScaffold(BuildContext context, Widget child) {
  return WillPopScope(
    onWillPop: () async {
      // Try to pop any nested navigator first. maybePop returns true if pop happened.
      final didPop = await Navigator.maybePop(context);
      if (didPop) return false;

      // If we're not on the home tab, navigate to home instead of exiting the app.
      final location = GoRouter.of(context).location;
      if (location != '/home') {
        context.go('/home');
        return false;
      }

      // Otherwise allow the system to handle the back button (exit app).
      return true;
    },
    child: Scaffold(
      body: child,
      bottomNavigationBar: const BottomNavBar(),
      // floatingActionButton: const GlobalFAB(),
      // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    ),
  );
}

final appRoutes = <RouteBase>[
  ShellRoute(
    builder: (context, state, child) => _shellScaffold(context, child),
    routes: [
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/feed', builder: (context, state) => const FeedScreen()),
      GoRoute(
          path: '/community',
          builder: (context, state) => const CommunityScreen()),
      GoRoute(
          path: '/adopt',
          builder: (context, state) => const AdoptionGalleryScreen()),
      GoRoute(
          path: '/profile', builder: (context, state) => const ProfileScreen()),
    ],
  ),

  // Auth & primary flows
  GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
  GoRoute(
      path: '/register', builder: (context, state) => const RegisterScreen()),
  GoRoute(
      path: '/add-sighting',
      builder: (context, state) => const AddSightingScreen()),

  // Emergency flows
  GoRoute(
      path: '/report-emergency',
      builder: (context, state) => const ReportEmergencyScreen()),
  GoRoute(
      path: '/emergency-directory',
      builder: (context, state) => const EmergencyDirectoryScreen()),

  // Animal & pet flows
  GoRoute(
      path: '/animal-profile/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return AnimalProfileScreen(petId: id);
      }),
  GoRoute(
      path: '/register-pet',
      builder: (context, state) =>
          const Scaffold(body: Center(child: Text('Register Pet')))),

  // Drives & missions
  GoRoute(
      path: '/create-drive',
      builder: (context, state) =>
          const Scaffold(body: Center(child: Text('Create Drive')))),
  GoRoute(
      path: '/mission-dashboard/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return Scaffold(body: Center(child: Text('Mission Dashboard: $id')));
      }),
];

final appRouter = GoRouter(initialLocation: '/home', routes: appRoutes);

/// Provides a GoRouter wired to auth state so we can redirect unauthenticated users
final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      // While auth provider is still restoring state, show the splash screen.
      if (auth is AsyncLoading) {
        return '/splash';
      }
      final loggingIn =
          state.location == '/login' || state.location == '/register';

      // If not logged in, send user to /login unless they're already there.
      if (auth.asData?.value == null && !loggingIn) {
        return '/login';
      }

      // If logged in and trying to go to login, send to home.
      if (auth.asData?.value != null && loggingIn) {
        return '/home';
      }

      return null;
    },
    routes: [
      ...appRoutes,
      GoRoute(
          path: '/splash', builder: (context, state) => const SplashScreen()),
    ],
  );
});
