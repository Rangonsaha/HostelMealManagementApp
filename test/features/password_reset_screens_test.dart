import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/auth/token_storage.dart';
import 'package:hostel_meal/features/auth/data/auth_repository.dart';
import 'package:hostel_meal/features/auth/domain/auth_models.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/auth/presentation/forgot_password_screen.dart';
import 'package:hostel_meal/features/auth/presentation/reset_password_screen.dart';
import 'package:hostel_meal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AuthRepository {}

class _MemoryStorage extends TokenStorage {
  StoredSession? saved;
  @override
  Future<StoredSession?> read() async => saved;
  @override
  Future<void> save(StoredSession session) async => saved = session;
  @override
  Future<void> clear() async => saved = null;
}

void main() {
  late _MockRepo repo;
  late _MemoryStorage storage;

  setUp(() {
    repo = _MockRepo();
    storage = _MemoryStorage(); // signed out
  });

  Future<ProviderContainer> container(WidgetTester tester) async {
    final c = ProviderContainer(
      retry: (_, __) => null,
      overrides: [authRepositoryProvider.overrideWithValue(repo), tokenStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(c.dispose);
    c.read(authControllerProvider);
    await tester.pump();
    await tester.pump();
    return c;
  }

  Future<ProviderContainer> pumpReset(WidgetTester tester) async {
    final c = await container(tester);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ResetPasswordScreen(email: 'a@b.com'),
        ),
      ),
    );
    await tester.pump();
    return c;
  }

  Future<void> fillReset(WidgetTester tester, {String code = '123456', String password = 'New-Password-456', String? confirm}) async {
    await tester.enterText(find.byKey(const Key('reset.code')), code);
    await tester.enterText(find.byKey(const Key('reset.password')), password);
    await tester.enterText(find.byKey(const Key('reset.confirm')), confirm ?? password);
    await tester.tap(find.byKey(const Key('reset.submit')));
    await tester.pump();
    await tester.pump();
  }

  Finder resend() => find.byKey(const Key('reset.resend'));
  bool resendEnabled(WidgetTester t) => t.widget<TextButton>(resend()).onPressed != null;

  testWidgets('forgot screen sends the code and opens the reset screen', (tester) async {
    when(() => repo.forgotPassword(email: any(named: 'email'), language: any(named: 'language'))).thenAnswer((_) async {});
    final c = await container(tester);
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const Text('login screen')),
        GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
        GoRoute(path: '/reset-password', builder: (_, state) => Text('reset for ${state.uri.queryParameters['email']}')),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();
    router.push('/forgot-password'); // as the login screen's link does
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('forgot.email')), ' a@b.com ');
    await tester.tap(find.byKey(const Key('forgot.submit')));
    await tester.pumpAndSettle();
    verify(() => repo.forgotPassword(email: 'a@b.com', language: 'en')).called(1);
    expect(find.text('reset for a@b.com'), findsOneWidget);
    expect(find.byType(ForgotPasswordScreen), findsNothing); // replaced, not stacked
    // Back (the Android gesture) returns to login instead of closing the app.
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('login screen'), findsOneWidget);
  });

  testWidgets('forgot screen rejects an invalid email without calling the API', (tester) async {
    final c = await container(tester);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ForgotPasswordScreen(),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('forgot.email')), 'not-an-email');
    await tester.tap(find.byKey(const Key('forgot.submit')));
    await tester.pump();
    verifyNever(() => repo.forgotPassword(email: any(named: 'email'), language: any(named: 'language')));
  });

  testWidgets('reset screen shows the email', (tester) async {
    await pumpReset(tester);
    expect(find.textContaining('a@b.com'), findsOneWidget);
  });

  testWidgets('reset screen rejects mismatched passwords without calling the API', (tester) async {
    await pumpReset(tester);
    await fillReset(tester, confirm: 'Something-Else-1');
    expect(find.text('Passwords do not match'), findsOneWidget);
    verifyNever(() => repo.resetPassword(email: any(named: 'email'), code: any(named: 'code'), newPassword: any(named: 'newPassword')));
  });

  testWidgets('reset screen asks for the code when it is empty', (tester) async {
    await pumpReset(tester);
    await fillReset(tester, code: '');
    expect(find.text('Enter the code from the email'), findsOneWidget);
    verifyNever(() => repo.resetPassword(email: any(named: 'email'), code: any(named: 'code'), newPassword: any(named: 'newPassword')));
  });

  testWidgets('reset screen submits Bangla digits as typed and signs in', (tester) async {
    when(() => repo.resetPassword(email: any(named: 'email'), code: any(named: 'code'), newPassword: any(named: 'newPassword')))
        .thenAnswer((_) async => AuthResponse(
              accessToken: 't',
              expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
              user: UserProfile(id: 1, name: 'A', email: 'a@b.com', createdAt: DateTime.utc(2026)),
            ));
    final c = await pumpReset(tester);
    await fillReset(tester, code: '১২৩৪৫৬');
    verify(() => repo.resetPassword(email: 'a@b.com', code: '১২৩৪৫৬', newPassword: 'New-Password-456')).called(1);
    expect(c.read(authControllerProvider), isA<AuthSignedIn>());
    c.dispose();
  });

  testWidgets('reset screen shows the translated message for reset_code_invalid', (tester) async {
    when(() => repo.resetPassword(email: any(named: 'email'), code: any(named: 'code'), newPassword: any(named: 'newPassword')))
        .thenThrow(ApiException.fromResponse(400, {'title': 'Server English text.', 'status': 400, 'code': 'reset_code_invalid'}));
    await pumpReset(tester);
    await fillReset(tester);
    expect(find.text('That code is wrong or has expired. Request a new one.'), findsOneWidget);
    expect(find.text('Server English text.'), findsNothing);
  });

  testWidgets('resend is disabled for 60 seconds, then calls forgotPassword again', (tester) async {
    when(() => repo.forgotPassword(email: any(named: 'email'), language: any(named: 'language'))).thenAnswer((_) async {});
    await pumpReset(tester);
    expect(resendEnabled(tester), isFalse);
    await tester.pump(const Duration(seconds: 59));
    expect(resendEnabled(tester), isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(resendEnabled(tester), isTrue);
    await tester.tap(resend());
    await tester.pump();
    verify(() => repo.forgotPassword(email: 'a@b.com', language: 'en')).called(1);
    expect(resendEnabled(tester), isFalse);
  });
}
