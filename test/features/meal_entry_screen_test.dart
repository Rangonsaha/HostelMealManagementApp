import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:hostel_meal/features/meals/presentation/meal_entry_screen.dart';
import 'package:hostel_meal/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockMeals extends Mock implements MealsRepository {}

final _today = DhakaClock().today();

MealRequest _r(int id, int userId, String name, int type, MealRequestStatus s, double q) => MealRequest(
  id: id,
  userId: userId,
  userName: name,
  mealTypeId: type,
  mealType: type == 1 ? 'Breakfast' : 'Lunch',
  mealDate: _today,
  quantity: q,
  status: s,
  requestedAt: DateTime.utc(2026, 12, 19, 5, 40),
);

const _members = [
  HostelMember(userId: 24, name: 'Rafi Hasan', role: 'member', isActive: true, phone: '01711004251'),
  HostelMember(userId: 68, name: 'Naim Islam', role: 'member', isActive: true, phone: '01711001562'),
  HostelMember(userId: 37, name: 'Sabbir Hossain', role: 'member', isActive: true, phone: '01711006093'),
];

void main() {
  late _MockMeals repo;

  setUpAll(() => registerFallbackValue(DateTime(2026)));
  setUp(() => repo = _MockMeals());

  void stubCreate(Future<MealRequest> Function(Invocation) answer) => when(
    () => repo.create(
      any(),
      mealTypeId: any(named: 'mealTypeId'),
      mealDate: any(named: 'mealDate'),
      quantity: any(named: 'quantity'),
      userId: any(named: 'userId'),
    ),
  ).thenAnswer(answer);

  const twoTypes = [
    LookupItem(id: 1, name: 'Breakfast', isActive: true),
    LookupItem(id: 2, name: 'Lunch', isActive: true),
  ];
  const threeTypes = [...twoTypes, LookupItem(id: 3, name: 'Dinner', isActive: true)];

  Future<void> pump(
    WidgetTester tester, {
    bool smallBangla = false,
    List<LookupItem> types = twoTypes,
    List<int> served = const [],
  }) async {
    tester.view.physicalSize = smallBangla ? const Size(360 * 3, 720 * 3) : const Size(390 * 3, 844 * 3);
    if (smallBangla) {
      Intl.defaultLocale = 'bn';
      addTearDown(() => Intl.defaultLocale = null);
    }
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          mealsRepositoryProvider.overrideWithValue(repo),
          currentUserIdProvider.overrideWithValue(1),
          hostelMembersProvider.overrideWith((ref, a) async => _members),
          hostelDetailProvider.overrideWith(
            (ref, id) async => HostelDetail(
              id: id,
              name: 'H',
              fixedMealEnabled: false,
              fixedMealQuantity: 0,
              createdAt: DateTime.utc(2026),
              yourRole: 'admin',
              mealTypeIds: served,
            ),
          ),
          mealTypesProvider.overrideWith((ref) async => types),
          mealRequestsProvider.overrideWith(
            (ref, q) async => [
              _r(10, 24, 'Rafi Hasan', 2, MealRequestStatus.pending, 2),
              _r(11, 68, 'Naim Islam', 2, MealRequestStatus.approved, 1),
            ],
          ),
          dailyMealsProvider.overrideWith(
            (ref, q) async => [
              DailyMeal(
                id: 1,
                userId: 68,
                userName: 'Naim Islam',
                mealTypeId: 2,
                mealType: 'Lunch',
                mealDate: _today,
                quantity: 1,
                fixedQuantity: 0,
                manualQuantity: 1,
              ),
            ],
          ),
        ],
        child: MaterialApp(
          locale: smallBangla ? const Locale('bn') : null,
          supportedLocales: supportedAppLocales,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(smallBangla ? 1.3 : 1)),
            child: child!,
          ),
          home: const MealEntryScreen(hostelId: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder box(int userId, int type) => find.byKey(ValueKey('entry-$userId-$type'));
  Finder field(int userId, int type) => find.descendant(of: box(userId, type), matching: find.byType(TextField));

  Finder plus(String name, String meal) => find.byTooltip('$name, $meal: one meal more');
  Finder minus(String name, String meal) => find.byTooltip('$name, $meal: one meal less');

  Future<void> type(WidgetTester tester, int userId, int mealType, String text) async {
    await tester.enterText(field(userId, mealType), text);
    await tester.pump();
  }

  testWidgets('one row per member with a box per meal; no meal switch', (tester) async {
    await pump(tester);
    expect(find.byType(SegmentedButton<int>), findsNothing);
    expect(find.text('Breakfast'), findsNWidgets(3), reason: 'each row names its meals');
    expect(find.text('Lunch'), findsNWidgets(3));
    expect(find.text('Rafi Hasan'), findsOneWidget);
    expect(find.text('ID 24 · ••4251'), findsOneWidget);
    expect(find.text('No changes'), findsOneWidget);
    expect(find.text('Breakfast 0 · Lunch 1'), findsOneWidget, reason: 'the pending 2 does not count yet');
    expect(field(37, 1), findsOneWidget);
    expect(field(37, 2), findsOneWidget);
    expect(field(24, 2), findsNothing, reason: 'a waiting request is decided, not typed over');
    expect(field(24, 1), findsOneWidget, reason: 'the rest of a waiting member\'s row stays editable');
  });

  testWidgets('a waiting request shows a waiting box; approve from its dialog', (tester) async {
    when(() => repo.approve(1, 10)).thenAnswer((_) async => _r(10, 24, 'Rafi Hasan', 2, MealRequestStatus.approved, 2));
    await pump(tester);
    await tester.tap(box(24, 2));
    await tester.pumpAndSettle();
    expect(find.text('Asked for 2'), findsOneWidget);
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    verify(() => repo.approve(1, 10)).called(1);
  });

  testWidgets('edits in different meals of the same day are reviewed together', (tester) async {
    await pump(tester);
    await type(tester, 37, 1, '1'); // Sabbir breakfast 0 → 1
    await type(tester, 68, 2, '2'); // Naim lunch 1 → 2
    expect(find.text('Review changes (2)'), findsOneWidget);

    await tester.tap(find.text('Review changes (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Check before saving'), findsOneWidget);
    expect(find.text('ID 37 · ••6093 · Breakfast'), findsOneWidget);
    expect(find.text('ID 68 · ••1562 · Lunch'), findsOneWidget);
    expect(find.text('ID 24 · ••4251 · Lunch'), findsNothing);
  });

  testWidgets('confirm and save sends each change once, even on a double tap', (tester) async {
    final gate = Completer<MealRequest>();
    stubCreate((_) => gate.future);
    await pump(tester);
    await type(tester, 37, 1, '1');
    await tester.tap(find.text('Review changes (1)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm and save'));
    await tester.pump();
    expect(find.text('Saving…'), findsWidgets);
    await tester.tap(find.text('Saving…').last, warnIfMissed: false);
    await tester.pump();

    gate.complete(_r(20, 37, 'Sabbir Hossain', 1, MealRequestStatus.approved, 1));
    await tester.pumpAndSettle();
    verify(() => repo.create(1, mealTypeId: 1, mealDate: _today, quantity: 1, userId: 37)).called(1);
    expect(find.text('Meal entries saved: 1'), findsOneWidget);
  });

  testWidgets('a refused change marks only that box and names the meal', (tester) async {
    stubCreate((_) async => throw ApiException(kind: ApiErrorKind.conflict, statusCode: 409));
    await pump(tester);
    await type(tester, 37, 1, '1');
    await tester.tap(find.text('Review changes (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm and save'));
    await tester.pumpAndSettle();
    expect(find.text('0 saved, 1 not saved. Check the red rows.'), findsOneWidget);
    expect(find.text('Review changes (1)'), findsOneWidget);
    expect(find.textContaining('Breakfast: '), findsOneWidget);
    expect(find.textContaining('Lunch: '), findsNothing);
  });

  testWidgets('the date cannot change while edits are unsaved', (tester) async {
    await pump(tester);
    await type(tester, 37, 1, '1');
    await tester.tap(find.byTooltip('Next day'));
    await tester.pump();
    expect(find.text('Save or discard your changes before changing the date'), findsOneWidget);
    expect(find.textContaining('Not today'), findsNothing);
  });

  testWidgets('typing a Bangla decimal sets a half meal', (tester) async {
    await pump(tester);
    await type(tester, 37, 1, '০.৫');
    expect(find.text('Review changes (1)'), findsOneWidget);
    await tester.tap(find.text('Review changes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('0.5'), findsWidgets);
  });

  testWidgets('Next moves to the next box in the row', (tester) async {
    await pump(tester);
    await tester.tap(field(37, 1));
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(tester.widget<TextField>(field(37, 2)).focusNode!.hasFocus, isTrue);
  });

  testWidgets('typing keeps the keyboard on the box, then Next moves on', (tester) async {
    await pump(tester);
    await type(tester, 37, 1, '1');
    expect(tester.widget<TextField>(field(37, 1)).focusNode!.hasFocus, isTrue, reason: 'first edit must not drop focus');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(tester.widget<TextField>(field(37, 2)).focusNode!.hasFocus, isTrue);
  });

  testWidgets('under Not entered, a row stays while its meals are typed', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Not entered 1'));
    await tester.pumpAndSettle();
    await type(tester, 37, 1, '1');
    expect(field(37, 2), findsOneWidget, reason: 'the member\'s Lunch box is still there to fill');
    expect(tester.widget<TextField>(field(37, 1)).focusNode!.hasFocus, isTrue);
  });

  testWidgets('a screen reader can open a waiting request, and hears whose meal it is', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    final node = tester.getSemantics(find.bySemanticsLabel(RegExp(r'^Rafi Hasan, Lunch: Waiting')));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('+ adds a meal and − takes it back', (tester) async {
    await pump(tester);
    await tester.tap(plus('Sabbir Hossain', 'Breakfast'));
    await tester.pump();
    expect(find.text('Review changes (1)'), findsOneWidget);
    await tester.tap(minus('Sabbir Hossain', 'Breakfast'));
    await tester.pump();
    expect(find.text('No changes'), findsOneWidget);
  });

  testWidgets('− is off at zero; + adds to a typed half meal', (tester) async {
    await pump(tester);
    final off = find.ancestor(of: minus('Sabbir Hossain', 'Breakfast'), matching: find.byType(IconButton));
    expect(tester.widget<IconButton>(off).onPressed, isNull);
    await type(tester, 37, 1, '০.৫');
    await tester.tap(plus('Sabbir Hossain', 'Breakfast'));
    await tester.pump();
    await tester.tap(find.text('Review changes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('1.5'), findsWidgets);
  });

  testWidgets('on a 360 dp phone with three meals a box is wide enough for a half meal', (tester) async {
    await pump(tester, smallBangla: true, types: threeTypes);
    expect(tester.getSize(field(68, 1)).width, greaterThanOrEqualTo(40));
  });

  testWidgets('a hostel serving two meals shows two columns', (tester) async {
    await pump(tester, types: threeTypes, served: [2, 3]);
    expect(find.text('Breakfast'), findsNothing);
    expect(find.text('Lunch'), findsNWidgets(3));
    expect(find.text('Dinner'), findsNWidgets(3));
    expect(field(37, 1), findsNothing);
    expect(field(37, 3), findsOneWidget);
  });

  testWidgets('fits a small phone in Bangla at 1.3x text, three meals, review sheet open', (tester) async {
    await pump(tester, smallBangla: true, types: threeTypes);
    expect(tester.takeException(), isNull);
    await tester.tap(box(24, 2));
    await tester.pumpAndSettle();
    expect(find.text('২টি মিল চেয়েছেন'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tapAt(const Offset(8, 8)); // close the dialog
    await tester.pumpAndSettle();
    final sabbirPlus = find.byTooltip('Sabbir Hossain, সকাল: এক মিল বাড়ান');
    await tester.scrollUntilVisible(
      sabbirPlus,
      200,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
    );
    await tester.ensureVisible(sabbirPlus);
    await tester.pumpAndSettle();
    await tester.tap(sabbirPlus);
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('পরিবর্তন যাচাই করুন (১)'));
    await tester.pumpAndSettle();
    expect(find.text('পরিবর্তনগুলো যাচাই করুন'), findsOneWidget);
    expect(find.text('আইডি ৩৭ · ••৬০৯৩ · সকাল'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
