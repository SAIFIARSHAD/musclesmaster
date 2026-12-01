
import 'package:go_router/go_router.dart';

import '../../core/network/api_client.dart';
import '../../features/auth/login_screen.dart';
import '../../features/member/member_dashboard.dart';
import '../../features/trainer/trainer_dashboard.dart';
import 'app_routes.dart';

// Common logout function for Member and Trainer
Future<void> _handleLogout() async {
  try {
    await ApiClient.dio.post('auth/logout');
  } catch (error) {
    // Local session will still be cleared if API fails.
  } finally {
    await ApiClient.clearSession();
  }

  appRouter.go(AppRoutes.login);
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,

  routes: [
    GoRoute(
      path: AppRoutes.splash,
      redirect: (context, state) => AppRoutes.login,
    ),

    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),

    // MEMBER DASHBOARD
    GoRoute(
      path: AppRoutes.memberDashboard,
      builder: (context, state) {
        final extra = state.extra;

        if (extra is! Map) {
          return const LoginScreen();
        }

        return MemberDashboard(
          userName: extra['userName']?.toString() ?? 'Member',
          branchName:
              extra['branchName']?.toString() ?? 'Branch not assigned',
          branchId: extra['branchId']?.toString() ?? 'N/A',
          onLogout: _handleLogout,
        );
      },
    ),

    // TRAINER DASHBOARD
    GoRoute(
      path: AppRoutes.trainerDashboard,
      builder: (context, state) {
        final extra = state.extra;

        if (extra is! Map) {
          return const LoginScreen();
        }

        return TrainerDashboard(
          userName: extra['userName']?.toString() ?? 'Trainer',
          branchName:
              extra['branchName']?.toString() ?? 'Branch not assigned',
          branchId: extra['branchId']?.toString() ?? 'N/A',
          onLogout: _handleLogout,
        );
      },
    ),
  ],
);
