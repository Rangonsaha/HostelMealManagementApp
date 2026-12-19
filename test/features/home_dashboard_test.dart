import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/app.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/features/auth/domain/auth_models.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/home/presentation/home_screen.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/meals/data/meal_notifications.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:hostel_meal/features/meals/presentation/meal_entry_screen.dart';
import 'package:hostel_meal/features/meals/presentation/meals_screen.dart';
import 'package:hostel_meal/features/meals/presentation/request_meal_screen.dart';
import 'package:hostel_meal/features/money/data/money_repository.dart';
import 'package:hostel_meal/features/money/domain/money_models.dart';
import 'package:hostel_meal/features/money/presentation/expense_form_screen.dart';
import 'package:hostel_meal/features/money/presentation/payment_form_screen.dart';
import 'package:hostel_meal/features/reports/data/reports_repository.dart';
import 'package:hostel_meal/features/reports/domain/report_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _SignedIn extends AuthController {
  @override
  AuthState build() => AuthSignedIn(
    user: UserProfile(id: 1, name: 'Rafi', email: 'rafi@example.com', createdAt: DateTime.utc(2026)),
    expiresAt: DateTime.utc(2100),
  );
}

class _Meals extends Mock implements MealsRepository {}

final _today = DhakaClock().today();
DateTime _day(int offset) => DateTime(_today.year, _today.month, _today.day + offset);

MealRequest _request(MealRequestStatus status, {int user = 1, int day = 0, int revision = 0}) => MealRequest(
  id: user,
  userId: user,
  userName: user == 1 ? 'Rafi' : 'Karim',
  mealTypeId: 2,
  mealType: 'Lunch',
  mealDate: _day(day),
  quantity: 1.5,
  status: status,
  requestedAt: _today.toUtc().add(Duration(hours: 8, minutes: revision)),
  approvedAt: status == MealRequestStatus.approved ? _today.toUtc().add(Duration(hours: 9, minutes: revision)) : null,
);

void main() {
  late _Meals repo;
  late List<MealRequest> requests;
  late List<MealRequestQuery> queries;
  late int billLoads;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repo = _Meals();
    requests = [];
    queries = [];
    billLoads = 0;
  });

  Future<void> pump(WidgetTester t, {required bool admin}) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final role = admin ? 'admin' : 'member';
    await t.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          authControllerProvider.overrideWith(_SignedIn.new),
          myHostelsProvider.overrideWith((ref) async => [HostelSummary(id: 7, name: 'Hostel', role: role)]),
          hostelDetailProvider.overrideWith(
            (ref, id) async => HostelDetail(
              id: id,
              name: 'Hostel',
              yourRole: role,
              fixedMealEnabled: false,
              fixedMealQuantity: 0,
              createdAt: DateTime.utc(2026),
            ),
          ),
          hostelMembersProvider.overrideWith(
            (ref, q) async => const [
              HostelMember(userId: 1, name: 'Rafi', role: 'admin', isActive: true),
              HostelMember(userId: 2, name: 'Karim', role: 'member', isActive: true),
            ],
          ),
          expenseCategoriesProvider.overrideWith(
            (ref) async => const [LookupItem(id: 1, name: 'Rice', isActive: true)],
          ),
          mealTypesProvider.overrideWith((ref) async => const [LookupItem(id: 2, name: 'Lunch', isActive: true)]),
          mealsRepositoryProvider.overrideWithValue(repo),
          mealRequestsProvider.overrideWith((ref, q) async {
            queries.add(q);
            return requests
                .where(
                  (r) =>
                      (q.status == null || r.status == q.status) &&
                      !r.mealDate.isBefore(q.from) &&
                      !r.mealDate.isAfter(q.to),
                )
                .toList();
          }),
          dailyMealsProvider.overrideWith(
            (ref, q) async => [
              for (final user in [1, 2])
                DailyMeal(
                  id: user,
                  userId: user,
                  userName: 'Name',
                  mealTypeId: 2,
                  mealType: 'Lunch',
                  mealDate: _today,
                  quantity: user + .5,
                  fixedQuantity: 1,
                  manualQuantity: user - .5,
                ),
            ],
          ),
          paymentsProvider.overrideWith(
            (ref, q) async => [
              for (final user in [1, 2])
                Payment(
                  id: user,
                  userId: user,
                  userName: 'Payer $user',
                  paymentDate: _today,
                  amount: 100.0 * user,
                  receivedBy: 1,
                  receivedByName: 'Manager',
                  description: 'Payment $user',
                  createdAt: _today,
                ),
            ],
          ),
          expensesProvider.overrideWith(
            (ref, q) async => [
              Expense(
                id: 1,
                categoryId: 1,
                category: 'Rice',
                amount: 120,
                expenseDate: _today,
                createdBy: 1,
                createdByName: 'Manager',
                createdAt: _today,
              ),
            ],
          ),
          expenseSummaryProvider.overrideWith((ref, q) async => const []),
          mealSummaryProvider.overrideWith((ref, q) async => const []),
          paymentSummaryProvider.overrideWith((ref, q) async => const []),
          billingProvider.overrideWith((ref, q) async {
            billLoads++;
            return MonthlyBilling(
              year: q.month.year,
              month: q.month.month,
              isPastPeriod: false,
              totals: const BillingTotals(
                totalMeals: 4,
                foodExpense: 400,
                nonFoodExpense: 60,
                nonFoodSharerCount: 2,
                mealRate: 100,
              ),
              members: const [
                BillingMember(
                  userId: 2,
                  userName: 'Karim',
                  membershipStatus: 'active',
                  sharesNonFood: true,
                  meals: 2.5,
                  foodCost: 250,
                  nonFoodShare: 30,
                  payable: 280,
                  paid: 200,
                  balance: 80,
                ),
                BillingMember(
                  userId: 1,
                  userName: 'Rafi',
                  membershipStatus: 'active',
                  sharesNonFood: true,
                  meals: 1.5,
                  foodCost: 150,
                  nonFoodShare: 30,
                  payable: 180,
                  paid: 100,
                  balance: 80,
                ),
              ],
              foodCategories: const [],
              roundingRule: '',
              warnings: const [],
              limitations: const [],
            );
          }),
        ],
        child: const HostelMealApp(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  }

  testWidgets('Reports enables PDF export and opens the drawer with a swipe', (t) async {
    await pump(t, admin: true);
    await t.tap(find.text('Reports'));
    await t.pumpAndSettle();
    final download = find.byTooltip('Download monthly report (PDF)');
    expect(download, findsOneWidget);
    expect(t.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.download_rounded)).onPressed, isNotNull);
    await t.dragFrom(const Offset(2, 300), const Offset(310, 0));
    await t.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
  });

  for (final admin in [true, false]) {
    testWidgets('four tabs and role-aware drawer (admin $admin)', (t) async {
      await pump(t, admin: admin);
      expect(find.byType(NavigationDestination), findsNWidgets(4));
      expect(find.text('More'), findsNothing);
      await t.tap(find.byIcon(Icons.menu_rounded));
      await t.pumpAndSettle();
      expect(find.text('Members'), findsOneWidget);
      expect(find.text('Fixed meals'), admin ? findsOneWidget : findsNothing);
      await t.tap(find.text('Rafi'));
      await t.pumpAndSettle();
      expect(find.byType(Drawer), findsNothing);
      expect(find.byType(HomeScreen), findsNothing);
    });
  }

  testWidgets('admin sees booked quantities, deposits, spending and net, and can backdate every shortcut', (t) async {
    requests.add(_request(MealRequestStatus.pending, user: 2));
    await pump(t, admin: true);
    expect(find.text('4'), findsNWidgets(2)); // daily and per-type, no pending or double-counted fixed meals
    expect(find.text(formatMoney(300)), findsOneWidget);
    expect(find.text(formatMoney(120)), findsOneWidget);
    expect(find.text(formatMoney(180)), findsOneWidget);
    expect(find.text('Request a meal'), findsNothing);
    expect(billLoads, 0);
    await t.tap(find.byTooltip('Previous day'));
    await t.pumpAndSettle();
    expect(find.text('0'), findsNWidgets(2));
    await t.tap(find.text('Enter meals'));
    await t.pumpAndSettle();
    expect(t.widget<MealEntryScreen>(find.byType(MealEntryScreen)).initialDate, _day(-1));
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Add deposit'));
    await t.pumpAndSettle();
    expect(t.widget<PaymentFormScreen>(find.byType(PaymentFormScreen)).initialDate, _day(-1));
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Add expense'));
    await t.pumpAndSettle();
    expect(t.widget<ExpenseFormScreen>(find.byType(ExpenseFormScreen)).initialDate, _day(-1));
  });

  testWidgets('member sees personal totals, only own activity and can request a meal', (t) async {
    requests.add(_request(MealRequestStatus.approved, user: 2));
    await pump(t, admin: false);
    expect(find.text(formatMoney(180)), findsOneWidget);
    expect(find.text(formatMoney(100)), findsOneWidget);
    expect(find.text(formatMoney(80)), findsOneWidget);
    expect(find.text(formatMoney(280)), findsNothing);
    expect(find.text('1.5'), findsOneWidget);
    expect(find.text('Enter meals'), findsNothing);
    expect(find.text('Your meal was approved'), findsNothing);
    expect(queries.every((q) => q.userId == 1), isTrue);
    await t.drag(find.byType(ListView).first, const Offset(0, -500));
    await t.pumpAndSettle();
    expect(find.textContaining('Payment 1'), findsOneWidget);
    expect(find.textContaining('Payment 2'), findsNothing);
    expect(find.text('Rice'), findsNothing);
    await t.drag(find.byType(ListView).first, const Offset(0, 500));
    await t.pumpAndSettle();
    await t.tap(find.text('Request a meal'));
    await t.pumpAndSettle();
    expect(find.byType(RequestMealScreen), findsOneWidget);
    expect(find.text('Send request'), findsOneWidget);
  });

  testWidgets('admin receives a new request at the booking horizon and approves it from the alert', (t) async {
    await pump(t, admin: true);
    requests.add(_request(MealRequestStatus.pending, user: 2, day: 90));
    await t.pump(const Duration(seconds: 31));
    await t.pumpAndSettle();
    expect(find.textContaining('Karim requested a meal'), findsOneWidget);
    expect(find.text('1 meal is waiting for approval'), findsOneWidget);
    expect(queries.every((q) => q.to.difference(q.from).inDays <= 91), isTrue);
    await t.tap(find.text('1 meal is waiting for approval'));
    await t.pumpAndSettle();
    expect(t.widget<MealsScreen>(find.byType(MealsScreen)).openApprovals, isTrue);
    when(() => repo.approve(7, 2)).thenAnswer((_) async {
      requests.clear();
      return _request(MealRequestStatus.approved, user: 2, day: 90);
    });
    expect(find.text('Karim'), findsOneWidget);
    await t.tap(find.byTooltip('Approve'));
    await t.pumpAndSettle();
    await t.tap(find.text('Approve'));
    await t.pumpAndSettle();
    verify(() => repo.approve(7, 2)).called(1);
    expect(find.text('Karim'), findsNothing);
  });

  testWidgets('approval refreshes the bill, opening the bell clears unread, and repeat polls stay quiet', (t) async {
    requests.add(_request(MealRequestStatus.pending));
    await pump(t, admin: false);
    final loads = billLoads;
    requests[0] = _request(MealRequestStatus.approved);
    await t.pump(const Duration(seconds: 31));
    await t.pumpAndSettle();
    expect(find.text('Your meal was approved'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(billLoads, greaterThan(loads));
    await t.tap(find.byTooltip('Meal notifications'));
    await t.pumpAndSettle();
    expect(find.text('Meal notifications'), findsOneWidget);
    await t.tapAt(const Offset(12, 30));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 8));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 31));
    await t.pumpAndSettle();
    expect(find.text('Your meal was approved'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    requests[0] = _request(MealRequestStatus.approved, revision: 5);
    await t.pump(const Duration(seconds: 31));
    await t.pumpAndSettle();
    expect(find.text('Your meal was approved'), findsOneWidget);
    await t.tap(find.text('Your meal was approved'));
    await t.pumpAndSettle();
    expect(t.widget<MealsScreen>(find.byType(MealsScreen)).initialMonth?.first, DateTime(_today.year, _today.month));
  });

  testWidgets('background polling stops and resume immediately picks up new requests', (t) async {
    await pump(t, admin: true);
    final before = queries.length;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    requests.add(_request(MealRequestStatus.pending, user: 2));
    await t.pump(const Duration(minutes: 2));
    expect(queries.length, before);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('1 meal is waiting for approval'), findsOneWidget);
  });

  test('notification history and active dates are adjacent across year boundaries', () {
    const inbox = (hostelId: 1, userId: 2, isAdmin: true);
    final date = DateTime(2027, 1, 1);
    final current = inbox.query(date);
    final history = inbox.query(date, history: true);
    expect(history.from, DateTime(2026, 12, 1));
    expect(history.to, DateTime(2026, 12, 30));
    expect(current.from, DateTime(2026, 12, 31));
    expect(current.to, DateTime(2027, 4, 1));
    expect(current.userId, isNull);
  });
}
