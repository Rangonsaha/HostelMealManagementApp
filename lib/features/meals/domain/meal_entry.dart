import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';

/// One member's meal of one type on the day being entered.
typedef SlotKey = ({int userId, int mealTypeId});

/// What the daily meal entry knows about one member's meal of one type on one day.
///
/// A booked meal has two parts: the fixed part, which only the admin-run "generate fixed
/// meals" books, and the added part, which is an approved meal request. The entry screen
/// edits only the added part, so the fixed part is never touched and nothing is counted twice.
class MealSlot {
  const MealSlot({required this.member, required this.mealTypeId, this.fixed = 0, this.request});

  final HostelMember member;
  final int mealTypeId;
  final double fixed;

  /// The request for this slot in any state. The API keeps at most one per slot.
  final MealRequest? request;

  SlotKey get key => (userId: member.userId, mealTypeId: mealTypeId);

  /// The added meals that count now: an approved request's quantity, else 0.
  double get added => request?.isApproved ?? false ? request!.quantity : 0;

  /// A member's own request waiting for an admin. It is approved or rejected, not edited here.
  bool get isPending => request?.isPending ?? false;

  bool get wasRejected => request?.status == MealRequestStatus.rejected;

  double get total => fixed + added;
}

/// Every active member's slots for one day, in a fixed member order that never changes
/// while the admin edits.
class MealEntryBoard {
  MealEntryBoard._(this.date, this.members, this.mealTypeIds, this._slots);

  factory MealEntryBoard.build({
    required DateTime date,
    required List<HostelMember> members,
    required List<int> mealTypeIds,
    required List<MealRequest> requests,
    required List<DailyMeal> daily,
  }) {
    final ordered = [...members.where((m) => m.isActive)]
      ..sort((a, b) {
        final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return byName != 0 ? byName : a.userId.compareTo(b.userId);
      });
    final fixed = <SlotKey, double>{};
    for (final d in daily.where((d) => _sameDay(d.mealDate, date))) {
      final k = (userId: d.userId, mealTypeId: d.mealTypeId);
      fixed[k] = (fixed[k] ?? 0) + d.fixedQuantity;
    }
    final byKey = <SlotKey, MealRequest>{};
    for (final r in requests.where((r) => _sameDay(r.mealDate, date))) {
      final k = (userId: r.userId, mealTypeId: r.mealTypeId);
      // Only one per slot is expected; if not, prefer the one that counts or waits.
      final prev = byKey[k];
      if (prev == null || _rank(r) > _rank(prev)) byKey[k] = r;
    }
    final slots = <SlotKey, MealSlot>{
      for (final m in ordered)
        for (final t in mealTypeIds)
          (userId: m.userId, mealTypeId: t): MealSlot(
            member: m,
            mealTypeId: t,
            fixed: fixed[(userId: m.userId, mealTypeId: t)] ?? 0,
            request: byKey[(userId: m.userId, mealTypeId: t)],
          ),
    };
    return MealEntryBoard._(date, ordered, mealTypeIds, slots);
  }

  final DateTime date;
  final List<HostelMember> members;
  final List<int> mealTypeIds;
  final Map<SlotKey, MealSlot> _slots;

  MealSlot slot(SlotKey key) => _slots[key]!;

  /// The rows for one meal type, in member order.
  List<MealSlot> forType(int mealTypeId) => [
    for (final m in members) _slots[(userId: m.userId, mealTypeId: mealTypeId)]!,
  ];

  /// One member's slots, one per meal type, in meal type order.
  List<MealSlot> forMember(int userId) => [for (final t in mealTypeIds) _slots[(userId: userId, mealTypeId: t)]!];

  /// Members' own requests still waiting, on this day, across all meal types.
  int get pendingCount => _slots.values.where((s) => s.isPending).length;

  /// Every unsaved change, by meal type and then member order. An edit equal to what is
  /// saved is not a change.
  List<MealEntryChange> changes(Map<SlotKey, double> edits) => [
    for (final t in mealTypeIds)
      for (final s in forType(t))
        if (edits.containsKey(s.key) && !s.isPending && edits[s.key] != s.added)
          MealEntryChange(slot: s, from: s.added, to: edits[s.key]!),
  ];

  static int _rank(MealRequest r) => switch (r.status) {
    MealRequestStatus.approved => 3,
    MealRequestStatus.pending => 2,
    MealRequestStatus.rejected => 1,
    MealRequestStatus.cancelled => 0,
  };
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// How saving one change reaches the API.
enum MealEntryOp {
  /// No approved meal yet: add one for the member (approved at once, because an admin adds it).
  add,

  /// Change the quantity of the approved meal.
  change,

  /// Set to 0: cancel the approved meal. Any fixed meal stays.
  remove,
}

class MealEntryChange {
  const MealEntryChange({required this.slot, required this.from, required this.to});

  final MealSlot slot;

  /// Added meals before and after. Fixed meals are not part of either.
  final double from;
  final double to;

  SlotKey get key => slot.key;

  MealEntryOp get op => from == 0
      ? MealEntryOp.add
      : to == 0
      ? MealEntryOp.remove
      : MealEntryOp.change;
}

/// The highest quantity the API accepts for one meal request.
const double maxMealQuantity = 99.99;

/// Rounds to the two decimals the API stores and keeps it within 0..[maxMealQuantity].
double normalizeQuantity(double q) => (q.clamp(0, maxMealQuantity) * 100).roundToDouble() / 100;

/// Reads a typed quantity, Bangla or ASCII digits, with an optional decimal point.
/// Empty text is 0. Returns null for anything else that is not a number.
double? parseQuantity(String text) {
  final t = asciiDigits(text.trim());
  if (t.isEmpty || t == '.') return 0;
  if (!RegExp(r'^\d*\.?\d*$').hasMatch(t)) return null;
  final v = double.tryParse(t.endsWith('.') ? '${t}0' : t);
  return v == null ? null : normalizeQuantity(v);
}

class MealEntrySaveResult {
  const MealEntrySaveResult({required this.saved, required this.failed});

  final List<SlotKey> saved;

  /// Changes the API refused, with the message to show on the row.
  final Map<SlotKey, String> failed;

  bool get allSaved => failed.isEmpty;
}

/// Sends each change to the API one at a time, so a refused change does not stop the rest.
/// The caller reloads the day afterwards; the refused changes stay as unsaved edits.
Future<MealEntrySaveResult> saveMealEntryChanges(
  MealsRepository repo, {
  required int hostelId,
  required DateTime date,
  required List<MealEntryChange> changes,
}) async {
  final saved = <SlotKey>[];
  final failed = <SlotKey, String>{};
  for (final c in changes) {
    try {
      switch (c.op) {
        case MealEntryOp.add:
          await repo.create(
            hostelId,
            mealTypeId: c.slot.mealTypeId,
            mealDate: date,
            quantity: c.to,
            userId: c.slot.member.userId,
          );
        case MealEntryOp.change:
          await repo.updateQuantity(hostelId, c.slot.request!.id, c.to);
        case MealEntryOp.remove:
          await repo.cancel(hostelId, c.slot.request!.id);
      }
      saved.add(c.key);
    } on ApiException catch (e) {
      failed[c.key] = e.userMessage;
    }
  }
  return MealEntrySaveResult(saved: saved, failed: failed);
}
