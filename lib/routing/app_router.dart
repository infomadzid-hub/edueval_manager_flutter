import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/providers/auth_provider.dart';
import '../presentation/screens/assessment_details/assessment_details_screen.dart';
import '../presentation/screens/assessments/assessments_list_screen.dart';
import '../presentation/screens/create_assessment/create_assessment_screen.dart';
import '../presentation/screens/dashboard/dashboard_screen.dart';
import '../presentation/screens/edit_assessment/edit_assessment_screen.dart';
import '../presentation/screens/login/login_screen.dart';
import '../presentation/screens/profile/profile_screen.dart';
import 'scaffold_with_nav.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _AuthListenable(ref),
    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider).isLoggedIn;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoggingIn) return '/login';
      if (isLoggedIn && isLoggingIn) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithNav(
          location: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/assessments',
            builder: (context, state) => const AssessmentsListScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/create-assessment',
        builder: (context, state) => const CreateAssessmentScreen(),
      ),
      GoRoute(
        path: '/assessment-details/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return AssessmentDetailsScreen(assessmentId: id);
        },
      ),
      GoRoute(
        path: '/edit-assessment/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return EditAssessmentScreen(assessmentId: id);
        },
      ),
    ],
  );
});

/// Bridges Riverpod's [authProvider] state changes to GoRouter's
/// [Listenable]-based refresh mechanism, so login/logout triggers redirects.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(this.ref) {
    ref.listen(authProvider, (previous, next) {
      if (previous?.isLoggedIn != next.isLoggedIn) {
        notifyListeners();
      }
    });
  }

  final Ref ref;
}
