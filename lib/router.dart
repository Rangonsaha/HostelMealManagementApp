import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/account/presentation/profile_screen.dart';
import 'package:hostel_meal/features/admin/presentation/fixed_meals_screen.dart';
import 'package:hostel_meal/features/admin/presentation/hostel_settings_screen.dart';
import 'package:hostel_meal/features/admin/presentation/join_codes_screen.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/auth/presentation/forgot_password_screen.dart';
import 'package:hostel_meal/features/auth/presentation/login_screen.dart';
import 'package:hostel_meal/features/auth/presentation/register_screen.dart';
import 'package:hostel_meal/features/auth/presentation/reset_password_screen.dart';
import 'package:hostel_meal/features/auth/presentation/splash_screen.dart';
import 'package:hostel_meal/features/auth/presentation/verify_email_screen.dart';
import 'package:hostel_meal/features/home/presentation/home_screen.dart';
import 'package:hostel_meal/features/hostels/presentation/create_hostel_screen.dart';
import 'package:hostel_meal/features/hostels/presentation/hostel_list_screen.dart';
import 'package:hostel_meal/features/hostels/presentation/hostel_shell.dart';
import 'package:hostel_meal/features/hostels/presentation/join_hostel_screen.dart';
import 'package:hostel_meal/features/hostels/presentation/members_screen.dart';
import 'package:hostel_meal/features/meals/presentation/meal_entry_screen.dart';
import 'package:hostel_meal/features/meals/presentation/meals_screen.dart';
import 'package:hostel_meal/features/meals/presentation/request_meal_screen.dart';
import 'package:hostel_meal/features/money/presentation/expense_form_screen.dart';
import 'package:hostel_meal/features/money/presentation/money_screen.dart';
import 'package:hostel_meal/features/money/presentation/payment_form_screen.dart';
import 'package:hostel_meal/features/reports/presentation/reports_screen.dart';

const _publicRoutes = {'/login', '/register', '/forgot-password', '/reset-password'};

/// Where to send the user for a given auth state and location. Null means "stay".
/// Kept pure so it can be unit-tested.
String? authRedirect(AuthState auth, String location) {
  final path = Uri.parse(location).path;
  switch (auth) {
    case AuthRestoring():
    case AuthOffline():
      return path == '/splash' ? null : '/splash';
    case AuthSignedOut():
      return _publicRoutes.contains(path) ? null : '/login';
    case AuthSignedIn(:final user):
      if (!user.emailVerified) return path == '/verify-email' ? null : '/verify-email';
      if (path == '/verify-email') return '/hostels';
      if (path == '/splash' || path == '/' || _publicRoutes.contains(path)) return '/hostels';
      return null;
  }
}

/// Bridges Riverpod auth changes to go_router's refreshListenable.
class _AuthRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

int _hostelId(GoRouterState state) => int.tryParse(state.pathParameters['hostelId'] ?? '') ?? 0;

DateTime? _entryDate(GoRouterState state) {
  final date = DateTime.tryParse(state.uri.queryParameters['date'] ?? '');
  if (date == null || date.year < 2000 || date.isAfter(DhakaClock().today())) return null;
  return DateTime(date.year, date.month, date.day);
}

YearMonth? _month(GoRouterState state) {
  final date = DateTime.tryParse(state.uri.queryParameters['date'] ?? '');
  return date == null ? null : YearMonth(date.year, date.month);
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.listen<AuthState>(authControllerProvider, (_, __) => refresh.ping());
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(ref.read(authControllerProvider), state.uri.toString()),
    routes: [
      GoRoute(path: '/', redirect: (_, __) => '/hostels'),
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) => ResetPasswordScreen(email: state.uri.queryParameters['email'] ?? ''),
      ),
      GoRoute(path: '/verify-email', builder: (_, __) => const VerifyEmailScreen()),
      GoRoute(
        path: '/hostels',
        builder: (_, state) => HostelListScreen(key: ValueKey(state.uri.toString())),
        routes: [
          GoRoute(path: 'create', builder: (_, __) => const CreateHostelScreen()),
          GoRoute(path: 'join', builder: (_, __) => const JoinHostelScreen()),
        ],
      ),
      GoRoute(path: '/h/:hostelId', redirect: (_, state) => '/h/${state.pathParameters['hostelId']}/home'),
      GoRoute(
        path: '/h/:hostelId/members',
        builder: (_, state) => MembersScreen(hostelId: _hostelId(state)),
      ),
      GoRoute(
        path: '/h/:hostelId/meals/entry',
        builder: (_, state) => MealEntryScreen(hostelId: _hostelId(state), initialDate: _entryDate(state)),
      ),
      GoRoute(
        path: '/h/:hostelId/meals/new',
        builder: (_, state) => RequestMealScreen(hostelId: _hostelId(state)),
      ),
      GoRoute(
        path: '/h/:hostelId/join-codes',
        builder: (_, state) => JoinCodesScreen(hostelId: _hostelId(state)),
      ),
      GoRoute(
        path: '/h/:hostelId/fixed-meals',
        builder: (_, state) => FixedMealsScreen(hostelId: _hostelId(state)),
      ),
      GoRoute(
        path: '/h/:hostelId/settings',
        builder: (_, state) => HostelSettingsScreen(hostelId: _hostelId(state)),
      ),
      GoRoute(path: '/account/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/account/password', builder: (_, __) => const ChangePasswordScreen()),
      GoRoute(
        path: '/h/:hostelId/expenses/new',
        builder: (_, state) => ExpenseFormScreen(hostelId: _hostelId(state), initialDate: _entryDate(state)),
      ),
      GoRoute(
        path: '/h/:hostelId/expenses/:expenseId',
        builder: (_, state) =>
            ExpenseFormScreen(hostelId: _hostelId(state), expenseId: int.tryParse(state.pathParameters['expenseId']!)),
      ),
      GoRoute(
        path: '/h/:hostelId/payments/new',
        builder: (_, state) => PaymentFormScreen(hostelId: _hostelId(state), initialDate: _entryDate(state)),
      ),
      GoRoute(
        path: '/h/:hostelId/payments/:paymentId',
        builder: (_, state) =>
            PaymentFormScreen(hostelId: _hostelId(state), paymentId: int.tryParse(state.pathParameters['paymentId']!)),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            HostelShell(hostelId: _hostelId(state), location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/h/:hostelId/home',
            pageBuilder: (_, state) => NoTransitionPage(child: HomeScreen(hostelId: _hostelId(state))),
          ),
          GoRoute(
            path: '/h/:hostelId/meals',
            pageBuilder: (_, state) => NoTransitionPage(
              child: MealsScreen(
                key: ValueKey(state.uri.toString()),
                hostelId: _hostelId(state),
                initialMonth: _month(state),
                openApprovals: state.uri.queryParameters['tab'] == 'approvals',
              ),
            ),
          ),
          GoRoute(
            path: '/h/:hostelId/money',
            pageBuilder: (_, state) => NoTransitionPage(
              child: MoneyScreen(
                key: ValueKey(state.uri.toString()),
                hostelId: _hostelId(state),
                initialMonth: _month(state),
                openPayments: state.uri.queryParameters['tab'] == 'payments',
              ),
            ),
          ),
          GoRoute(
            path: '/h/:hostelId/reports',
            pageBuilder: (_, state) => NoTransitionPage(child: ReportsScreen(hostelId: _hostelId(state))),
          ),
          GoRoute(
            path: '/h/:hostelId/more',
            redirect: (_, state) => '/h/${_hostelId(state)}/home',
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
