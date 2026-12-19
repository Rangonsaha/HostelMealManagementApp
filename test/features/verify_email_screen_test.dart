import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/auth/token_storage.dart';
import 'package:hostel_meal/features/auth/data/auth_repository.dart';
import 'package:hostel_meal/features/auth/domain/auth_models.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/auth/presentation/verify_email_screen.dart';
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
  final user = UserProfile(id: 1, name: 'A', email: 'a@b.com', createdAt: DateTime.utc(2026), emailVerified: false);

  setUp(() {
    repo = _MockRepo();
    storage = _MemoryStorage();
    storage.saved = StoredSession(accessToken: 't', expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)));
    when(() => repo.me()).thenAnswer((_) async => Me(user: user, memberships: const []));
  });

  Future<ProviderContainer> pump(WidgetTester tester) async {
    final container = ProviderContainer(
      retry: (_, __) => null,
      overrides: [authRepositoryProvider.overrideWithValue(repo), tokenStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    container.read(authControllerProvider);
    await tester.pump();
    await tester.pump();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VerifyEmailScreen(),
        ),
      ),
    );
    await tester.pump();
    return container;
  }

  Finder resend() => find.byKey(const Key('verify.resend'));
  bool resendEnabled(WidgetTester t) => t.widget<TextButton>(resend()).onPressed != null;

  testWidgets('shows the email and sends the raw Bangla digits', (tester) async {
    when(() => repo.verifyEmail(any()))
        .thenAnswer((_) async => UserProfile(id: 1, name: 'A', createdAt: DateTime.utc(2026)));
    final c = await pump(tester);
    expect(find.textContaining('a@b.com'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('verify.code')), '১২৩৪৫৬');
    await tester.tap(find.byKey(const Key('verify.submit')));
    await tester.pump();
    verify(() => repo.verifyEmail('১২৩৪৫৬')).called(1);
    expect((c.read(authControllerProvider) as AuthSignedIn).user.emailVerified, isTrue);
    c.dispose();
  });

  testWidgets('resend is disabled for 60 seconds then enabled', (tester) async {
    final c = await pump(tester);
    expect(resendEnabled(tester), isFalse);
    await tester.pump(const Duration(seconds: 59));
    expect(resendEnabled(tester), isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(resendEnabled(tester), isTrue);
    c.dispose();
  });

  testWidgets('resend calls the repository and restarts the countdown', (tester) async {
    when(() => repo.resendVerification(language: any(named: 'language'))).thenAnswer((_) async {});
    final c = await pump(tester);
    await tester.pump(const Duration(seconds: 60));
    await tester.tap(resend());
    await tester.pump();
    verify(() => repo.resendVerification(language: 'en')).called(1);
    expect(find.text('A new code is on its way.'), findsOneWidget);
    expect(resendEnabled(tester), isFalse);
    c.dispose();
  });

  testWidgets('429 uses Retry-After for the countdown', (tester) async {
    when(() => repo.resendVerification(language: any(named: 'language'))).thenThrow(
      ApiException.fromResponse(429, {
        'title': 'Too soon.',
        'status': 429,
        'code': 'verification_resend_too_soon',
      }, retryAfterSeconds: 20),
    );
    final c = await pump(tester);
    await tester.pump(const Duration(seconds: 60));
    await tester.tap(resend());
    await tester.pump();
    await tester.pump(const Duration(seconds: 19));
    expect(resendEnabled(tester), isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(resendEnabled(tester), isTrue);
    c.dispose();
  });

  testWidgets('a 400 shows the translated error for its code', (tester) async {
    when(() => repo.verifyEmail(any())).thenThrow(
      ApiException.fromResponse(400, {
        'title': 'Server English text.',
        'status': 400,
        'code': 'verification_code_invalid',
      }),
    );
    final c = await pump(tester);
    await tester.enterText(find.byKey(const Key('verify.code')), '123456');
    await tester.tap(find.byKey(const Key('verify.submit')));
    await tester.pump();
    await tester.pump();
    expect(find.text('That code is not correct.'), findsOneWidget);
    expect(find.text('Server English text.'), findsNothing);
    c.dispose();
  });

  testWidgets('daily send cap keeps resend disabled for the full Retry-After and says so', (tester) async {
    when(() => repo.resendVerification(language: any(named: 'language'))).thenThrow(
      ApiException.fromResponse(429, {
        'title': 'Please wait before requesting a new code.',
        'status': 429,
        'code': 'verification_resend_too_soon',
      }, retryAfterSeconds: 7200),
    );
    final c = await pump(tester);
    await tester.pump(const Duration(seconds: 60));
    await tester.tap(resend());
    await tester.pump();
    expect(find.text("You've reached today's limit of codes. Please try again later."), findsOneWidget);
    expect(find.text('Resend code in 2:00:00'), findsOneWidget);
    await tester.pump(const Duration(minutes: 10)); // well past the old 300 s clamp
    expect(resendEnabled(tester), isFalse);
    expect(find.text('Resend code in 1:50:00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6600));
    expect(resendEnabled(tester), isTrue);
    c.dispose();
  });

  test('formatWait shows m:ss and h:mm:ss', () {
    expect(formatWait(59), '0:59');
    expect(formatWait(61), '1:01');
    expect(formatWait(3600), '1:00:00');
    expect(formatWait(86399), '23:59:59');
  });

  testWidgets('sign out clears the session', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('verify.signout')));
    await tester.pump();
    await tester.pump();
    expect(c.read(authControllerProvider), isA<AuthSignedOut>());
    c.dispose();
  });

  testWidgets('a pasted code with a space is sent untruncated', (tester) async {
    when(() => repo.verifyEmail(any()))
        .thenAnswer((_) async => UserProfile(id: 1, name: 'A', createdAt: DateTime.utc(2026)));
    final c = await pump(tester);
    await tester.enterText(find.byKey(const Key('verify.code')), '123 456');
    await tester.tap(find.byKey(const Key('verify.submit')));
    await tester.pump();
    verify(() => repo.verifyEmail('123 456')).called(1);
    c.dispose();
  });
}
