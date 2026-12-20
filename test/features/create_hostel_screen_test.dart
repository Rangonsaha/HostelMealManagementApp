import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/admin/presentation/hostel_settings_screen.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/hostels/presentation/create_hostel_screen.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockHostels extends Mock implements HostelsRepository {}

const _types = [
  LookupItem(id: 1, name: 'Breakfast', isActive: true),
  LookupItem(id: 2, name: 'Lunch', isActive: true),
  LookupItem(id: 3, name: 'Dinner', isActive: true),
  LookupItem(id: 9, name: 'Old supper', isActive: false),
];

HostelDetail _hostel(int id, List<int> meals) => HostelDetail(
  id: id,
  name: 'Green House',
  fixedMealEnabled: false,
  fixedMealQuantity: 0,
  createdAt: DateTime.utc(2026),
  yourRole: 'admin',
  mealTypeIds: meals,
);

void main() {
  late _MockHostels repo;

  setUp(() => repo = _MockHostels());

  Future<void> pumpCreate(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const CreateHostelScreen()),
        GoRoute(path: '/h/:id/home', builder: (_, __) => const Text('HOME')),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          hostelsRepositoryProvider.overrideWithValue(repo),
          currentUserIdProvider.overrideWithValue(1),
          mealTypesProvider.overrideWith((ref) async => _types),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool ticked(WidgetTester tester, String meal) =>
      tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, meal)).value ?? false;

  Future<void> tapCreate(WidgetTester tester) async {
    final button = find.widgetWithText(PrimaryButton, 'Create hostel');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> untick(WidgetTester tester, String meal) async {
    final tile = find.widgetWithText(CheckboxListTile, meal);
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  void neverCreated() => verifyNever(
    () => repo.create(
      name: any(named: 'name'),
      address: any(named: 'address'),
      phone: any(named: 'phone'),
      mealTypeIds: any(named: 'mealTypeIds'),
    ),
  );

  testWidgets('offers every active meal, all ticked', (tester) async {
    await pumpCreate(tester);
    expect(find.text('Meals served'), findsOneWidget);
    expect(ticked(tester, 'Breakfast'), isTrue);
    expect(ticked(tester, 'Lunch'), isTrue);
    expect(ticked(tester, 'Dinner'), isTrue);
    expect(find.text('Old supper'), findsNothing);
  });

  testWidgets('with no meal ticked it asks for one and sends nothing', (tester) async {
    await pumpCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Green House');
    for (final m in ['Breakfast', 'Lunch', 'Dinner']) {
      await untick(tester, m);
    }
    await tapCreate(tester);
    expect(find.text('Choose at least one meal'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    neverCreated();
  });

  testWidgets('confirms the meals first; cancel sends nothing', (tester) async {
    await pumpCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Green House');
    await untick(tester, 'Breakfast');
    await tapCreate(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text("Meals can't be changed later"), findsOneWidget);
    expect(find.textContaining('Lunch, Dinner'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    neverCreated();
  });

  testWidgets('continue creates the hostel with the ticked meals', (tester) async {
    when(
      () => repo.create(
        name: any(named: 'name'),
        address: any(named: 'address'),
        phone: any(named: 'phone'),
        mealTypeIds: any(named: 'mealTypeIds'),
      ),
    ).thenAnswer((_) async => _hostel(7, [2, 3]));
    await pumpCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Green House');
    await untick(tester, 'Breakfast');
    await tapCreate(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    verify(
      () => repo.create(
        name: 'Green House',
        address: any(named: 'address'),
        phone: any(named: 'phone'),
        mealTypeIds: [2, 3],
      ),
    ).called(1);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('hostel settings show the meals served, read-only', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          currentUserIdProvider.overrideWithValue(1),
          mealTypesProvider.overrideWith((ref) async => _types),
          hostelDetailProvider.overrideWith((ref, id) async => _hostel(id, [2, 3])),
        ],
        child: const MaterialApp(home: HostelSettingsScreen(hostelId: 7)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Meals served'), findsOneWidget);
    expect(find.text('Lunch, Dinner'), findsOneWidget);
    expect(find.text("Set when the hostel was created. Can't be changed."), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(CheckboxListTile), findsNothing);
  });
}
