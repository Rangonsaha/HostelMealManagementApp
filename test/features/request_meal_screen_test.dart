import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/presentation/request_meal_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockMeals extends Mock implements MealsRepository {}

void main() {
  late _MockMeals repo;

  setUpAll(() => registerFallbackValue(DateTime(2026)));
  setUp(() => repo = _MockMeals());

  Future<void> pump(WidgetTester tester, {List<int> served = const []}) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          mealsRepositoryProvider.overrideWithValue(repo),
          currentUserIdProvider.overrideWithValue(2),
          mealTypesProvider.overrideWith(
            (ref) async => const [
              LookupItem(id: 1, name: 'Breakfast', isActive: true),
              LookupItem(id: 2, name: 'Lunch', isActive: true),
              LookupItem(id: 9, name: 'Old supper', isActive: false),
            ],
          ),
          hostelDetailProvider.overrideWith(
            (ref, id) async => HostelDetail(
              id: id,
              name: 'H',
              fixedMealEnabled: false,
              fixedMealQuantity: 0,
              createdAt: DateTime.utc(2026),
              yourRole: 'member',
              mealTypeIds: served,
            ),
          ),
        ],
        child: const MaterialApp(home: RequestMealScreen(hostelId: 1)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows only active meal types, no member picker for members', (tester) async {
    await pump(tester);
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Old supper'), findsNothing);
    expect(find.text('For member'), findsNothing);
  });

  testWidgets('offers only the meals the hostel serves', (tester) async {
    await pump(tester, served: [2]);
    expect(find.text('Breakfast'), findsNothing);
    expect(find.text('Lunch'), findsOneWidget);
  });

  testWidgets('invalid quantity is caught before calling the API', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextFormField), '0');
    await tester.tap(find.widgetWithText(PrimaryButton, 'Send request'));
    await tester.pump();
    expect(find.text('Must be at least 0.01'), findsOneWidget);
    verifyNever(
      () => repo.create(
        any(),
        mealTypeId: any(named: 'mealTypeId'),
        mealDate: any(named: 'mealDate'),
        quantity: any(named: 'quantity'),
      ),
    );
  });

  testWidgets('duplicate request (409) shows a friendly message', (tester) async {
    when(
      () => repo.create(
        any(),
        mealTypeId: any(named: 'mealTypeId'),
        mealDate: any(named: 'mealDate'),
        quantity: any(named: 'quantity'),
        userId: any(named: 'userId'),
      ),
    ).thenThrow(ApiException(kind: ApiErrorKind.conflict, statusCode: 409));
    await pump(tester);
    await tester.tap(find.text('Lunch'));
    await tester.tap(find.widgetWithText(PrimaryButton, 'Send request'));
    await tester.pumpAndSettle();
    expect(find.textContaining('already added this meal'), findsOneWidget);
    final captured = verify(
      () => repo.create(
        1,
        mealTypeId: captureAny(named: 'mealTypeId'),
        mealDate: any(named: 'mealDate'),
        quantity: captureAny(named: 'quantity'),
        userId: any(named: 'userId'),
      ),
    ).captured;
    expect(captured, [2, 1.0]);
  });

  test('MealRequestStatus parses API values', () {
    expect(MealRequestStatus.parse('approved'), MealRequestStatus.approved);
  });
}
