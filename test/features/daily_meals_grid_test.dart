import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/l10n/app_localizations.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:hostel_meal/features/meals/presentation/daily_meals_grid.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

final _d1 = DateTime(2026, 12, 10);
final _d2 = DateTime(2026, 12, 11);

DailyMeal _m(int userId, String name, int type, DateTime day, double qty, {double fixed = 0}) => DailyMeal(
  id: userId * 100 + type + day.day * 1000,
  userId: userId,
  userName: name,
  mealTypeId: type,
  mealType: const {1: 'Breakfast', 2: 'Lunch', 3: 'Dinner'}[type]!,
  mealDate: day,
  quantity: qty,
  fixedQuantity: fixed,
  manualQuantity: qty - fixed,
);

const _three = [
  LookupItem(id: 1, name: 'Breakfast', isActive: true),
  LookupItem(id: 2, name: 'Lunch', isActive: true),
  LookupItem(id: 3, name: 'Dinner', isActive: true),
];

void main() {
  Finder cell(DateTime day, int userId, int type) {
    final ymd = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    return find.byKey(ValueKey('daily-$ymd-$userId-$type'));
  }

  Future<void> pump(WidgetTester tester, List<Widget> rows, {bool smallBangla = false}) async {
    tester.view.physicalSize = smallBangla ? const Size(360 * 3, 720 * 3) : const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    if (smallBangla) {
      Intl.defaultLocale = 'bn';
      addTearDown(() => Intl.defaultLocale = null);
    }
    await tester.pumpWidget(
      MaterialApp(
        locale: smallBangla ? const Locale('bn') : null,
        supportedLocales: supportedAppLocales,
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(smallBangla ? 1.3 : 1)),
          child: child!,
        ),
        home: Scaffold(body: ListView(children: rows)),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('dailyMealColumns keeps served meals and adds eaten ones', () {
    final cols = dailyMealColumns(_three.sublist(1), [_m(24, 'Rafi Hasan', 1, _d1, 1)]);
    expect(cols.map((c) => c.id), [1, 2, 3]);
    expect(cols.first.name, 'Breakfast');
  });

  testWidgets('admin view: one line per member per day, a number per meal', (tester) async {
    await pump(
      tester,
      dailyMealsRows(
        meals: [_m(24, 'Rafi Hasan', 1, _d1, 1), _m(68, 'Naim Islam', 2, _d1, 2, fixed: 1)],
        columns: _three,
        byMember: true,
      ),
    );
    expect(find.text('Rafi Hasan'), findsOneWidget);
    expect(find.descendant(of: cell(_d1, 24, 1), matching: find.text('1')), findsOneWidget);
    expect(find.descendant(of: cell(_d1, 24, 3), matching: find.text('–')), findsOneWidget);
    expect(find.descendant(of: cell(_d1, 68, 2), matching: find.byIcon(Icons.push_pin_outlined)), findsOneWidget);
  });

  testWidgets('member view: one line per day, no names', (tester) async {
    await pump(
      tester,
      dailyMealsRows(
        meals: [_m(24, 'Rafi Hasan', 1, _d1, 1), _m(24, 'Rafi Hasan', 2, _d2, 1)],
        columns: _three,
        byMember: false,
      ),
    );
    expect(find.text('Rafi Hasan'), findsNothing);
    expect(find.descendant(of: cell(_d1, 24, 1), matching: find.text('1')), findsOneWidget);
    expect(find.descendant(of: cell(_d2, 24, 2), matching: find.text('1')), findsOneWidget);
  });

  testWidgets('a month of a big hostel is built as you scroll, not all at once', (tester) async {
    final month = [
      for (var day = 1; day <= 30; day++)
        for (var id = 1; id <= 40; id++) _m(id, 'Member $id', 2, DateTime(2026, 11, day), 1),
    ];
    await pump(tester, dailyMealsRows(meals: month, columns: _three, byMember: true));
    expect(cell(DateTime(2026, 11, 30), 1, 2), findsOneWidget, reason: 'newest day is on screen');
    expect(cell(DateTime(2026, 11, 1), 40, 2), findsNothing, reason: 'oldest day is not built yet');
  });

  testWidgets('fits 360 dp in Bangla at 1.3x with three meals and a long name', (tester) async {
    await pump(
      tester,
      dailyMealsRows(
        meals: [
          _m(24, 'Mohammad Abdur Rahman Chowdhury Siddiqui', 1, _d1, 12.5, fixed: 1),
          _m(24, 'Mohammad Abdur Rahman Chowdhury Siddiqui', 2, _d1, 2),
          _m(24, 'Mohammad Abdur Rahman Chowdhury Siddiqui', 3, _d1, 1.5),
        ],
        columns: _three,
        byMember: true,
      ),
      smallBangla: true,
    );
    expect(tester.takeException(), isNull);
  });
}
