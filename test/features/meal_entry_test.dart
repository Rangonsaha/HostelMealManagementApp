import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_entry.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:mocktail/mocktail.dart';

class _MockMeals extends Mock implements MealsRepository {}

final _day = DateTime(2026, 12, 19);

HostelMember _m(int id, String name, {bool active = true}) =>
    HostelMember(userId: id, name: name, role: 'member', isActive: active, phone: '+88017000042$id');

MealRequest _r(int id, int userId, int type, MealRequestStatus s, double q, {DateTime? date}) => MealRequest(
  id: id,
  userId: userId,
  userName: 'U$userId',
  mealTypeId: type,
  mealType: 'T$type',
  mealDate: date ?? _day,
  quantity: q,
  status: s,
  requestedAt: DateTime.utc(2026, 12, 19),
);

DailyMeal _d(int userId, int type, double fixed, double manual) => DailyMeal(
  id: userId * 10 + type,
  userId: userId,
  userName: 'U$userId',
  mealTypeId: type,
  mealType: 'T$type',
  mealDate: _day,
  quantity: fixed + manual,
  fixedQuantity: fixed,
  manualQuantity: manual,
);

MealEntryBoard _board() => MealEntryBoard.build(
  date: _day,
  members: [_m(3, 'sabbir'), _m(1, 'Rafi'), _m(2, 'Naim'), _m(9, 'Gone', active: false)],
  mealTypeIds: [1, 2],
  requests: [
    _r(10, 1, 2, MealRequestStatus.pending, 2),
    _r(11, 2, 2, MealRequestStatus.approved, 1),
    _r(12, 3, 2, MealRequestStatus.rejected, 1),
    _r(13, 2, 1, MealRequestStatus.cancelled, 1),
    _r(14, 3, 1, MealRequestStatus.approved, 1, date: DateTime(2026, 12, 18)), // another day
  ],
  daily: [_d(2, 2, 1, 1), _d(3, 1, 1, 0)],
);

void main() {
  test('rows are active members in a stable name order, every meal type present', () {
    final b = _board();
    expect(b.members.map((m) => m.name), ['Naim', 'Rafi', 'sabbir']);
    expect(b.forType(2).map((s) => s.member.userId), [2, 1, 3]);
    expect(b.forType(1).length, 3);
  });

  test('forMember lists one slot per meal type, in meal type order', () {
    final slots = _board().forMember(2);
    expect(slots.map((s) => s.mealTypeId), [1, 2]);
    expect(slots.every((s) => s.member.userId == 2), isTrue);
    expect(slots[1].added, 1);
  });

  test('a slot splits fixed and added meals; only approved requests count', () {
    final b = _board();
    final naimLunch = b.slot((userId: 2, mealTypeId: 2));
    expect([naimLunch.fixed, naimLunch.added, naimLunch.total], [1, 1, 2]);
    final rafiLunch = b.slot((userId: 1, mealTypeId: 2));
    expect(rafiLunch.isPending, isTrue);
    expect(rafiLunch.added, 0);
    final sabbirLunch = b.slot((userId: 3, mealTypeId: 2));
    expect(sabbirLunch.wasRejected, isTrue);
    expect(sabbirLunch.added, 0);
    final sabbirBreakfast = b.slot((userId: 3, mealTypeId: 1));
    expect(sabbirBreakfast.request, isNull, reason: 'the approved request is for another day');
    expect(sabbirBreakfast.fixed, 1);
    expect(b.pendingCount, 1);
  });

  test('changes: only real differences, never pending slots, in type then member order', () {
    final b = _board();
    final changes = b.changes({
      (userId: 3, mealTypeId: 2): 1, // rejected → add again
      (userId: 2, mealTypeId: 2): 1, // same as saved → not a change
      (userId: 1, mealTypeId: 2): 3, // pending → ignored
      (userId: 2, mealTypeId: 1): 0.5, // cancelled → add
      (userId: 3, mealTypeId: 1): 0, // nothing added and 0 → not a change
    });
    expect(changes.map((c) => (c.key.userId, c.key.mealTypeId, c.op)), [
      (2, 1, MealEntryOp.add),
      (3, 2, MealEntryOp.add),
    ]);
  });

  test('op: add from 0, remove to 0, otherwise change', () {
    final b = _board();
    final s = b.slot((userId: 2, mealTypeId: 2));
    expect(MealEntryChange(slot: s, from: 0, to: 1).op, MealEntryOp.add);
    expect(MealEntryChange(slot: s, from: 1, to: 0).op, MealEntryOp.remove);
    expect(MealEntryChange(slot: s, from: 1, to: 2).op, MealEntryOp.change);
  });

  test('parseQuantity reads Bangla and ASCII digits and decimals, rejects junk', () {
    expect(parseQuantity('১.৫'), 1.5);
    expect(parseQuantity('2'), 2);
    expect(parseQuantity('1.'), 1);
    expect(parseQuantity('.5'), 0.5);
    expect(parseQuantity(''), 0);
    expect(parseQuantity('1.234'), 1.23);
    expect(parseQuantity('150'), maxMealQuantity);
    expect(parseQuantity('1,5'), isNull);
    expect(parseQuantity('abc'), isNull);
  });

  group('saveMealEntryChanges', () {
    late _MockMeals repo;
    setUpAll(() => registerFallbackValue(DateTime(2026)));
    setUp(() => repo = _MockMeals());

    test('maps each change to create, update or cancel, and keeps going after a refusal', () async {
      final b = _board();
      final naimLunch = b.slot((userId: 2, mealTypeId: 2));
      final sabbirLunch = b.slot((userId: 3, mealTypeId: 2));
      final naimBreakfast = b.slot((userId: 2, mealTypeId: 1));
      when(
        () => repo.create(
          any(),
          mealTypeId: any(named: 'mealTypeId'),
          mealDate: any(named: 'mealDate'),
          quantity: any(named: 'quantity'),
          userId: any(named: 'userId'),
        ),
      ).thenAnswer((i) async {
        if (i.namedArguments[#userId] == 3) throw ApiException(kind: ApiErrorKind.conflict, statusCode: 409);
        return _r(20, 2, 1, MealRequestStatus.approved, 0.5);
      });
      when(() => repo.updateQuantity(any(), any(), any()))
          .thenAnswer((_) async => _r(11, 2, 2, MealRequestStatus.approved, 2));

      final result = await saveMealEntryChanges(
        repo,
        hostelId: 7,
        date: _day,
        changes: [
          MealEntryChange(slot: naimBreakfast, from: 0, to: 0.5),
          MealEntryChange(slot: sabbirLunch, from: 0, to: 1),
          MealEntryChange(slot: naimLunch, from: 1, to: 2),
        ],
      );

      verify(() => repo.create(7, mealTypeId: 1, mealDate: _day, quantity: 0.5, userId: 2)).called(1);
      verify(() => repo.updateQuantity(7, 11, 2)).called(1);
      expect(result.saved, [naimBreakfast.key, naimLunch.key]);
      expect(result.failed.keys, [sabbirLunch.key]);
      expect(result.allSaved, isFalse);
    });

    test('setting an approved meal to 0 cancels it', () async {
      final b = _board();
      final naimLunch = b.slot((userId: 2, mealTypeId: 2));
      when(() => repo.cancel(any(), any())).thenAnswer((_) async => _r(11, 2, 2, MealRequestStatus.cancelled, 1));
      final result = await saveMealEntryChanges(
        repo,
        hostelId: 7,
        date: _day,
        changes: [MealEntryChange(slot: naimLunch, from: 1, to: 0)],
      );
      verify(() => repo.cancel(7, 11)).called(1);
      expect(result.allSaved, isTrue);
    });
  });
}
