import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/features/common/refresh.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_entry.dart';

typedef MealEntryQuery = ({int hostelId, DateTime date});

/// Everything the entry screen needs for one day: the members' slots and the meal types the hostel serves.
final mealEntryBoardProvider = FutureProvider.autoDispose
    .family<({MealEntryBoard board, List<LookupItem> types}), MealEntryQuery>((ref, q) async {
      // Start every load before awaiting any, so they run together.
      final members = ref.watch(activeMembersProvider(q.hostelId).future);
      final types = ref.watch(hostelMealTypesProvider(q.hostelId).future);
      final requests = ref.watch(
        mealRequestsProvider((hostelId: q.hostelId, from: q.date, to: q.date, userId: null, status: null)).future,
      );
      final daily = ref.watch(
        dailyMealsProvider((hostelId: q.hostelId, from: q.date, to: q.date, userId: null)).future,
      );
      final active = (await types).where((t) => t.isActive).toList()..sort((a, b) => a.id.compareTo(b.id));
      final board = MealEntryBoard.build(
        date: q.date,
        members: await members,
        mealTypeIds: [for (final t in active) t.id],
        requests: await requests,
        daily: await daily,
      );
      return (board: board, types: active);
    });

/// The seeded meal types come from the API in English; show them in the app's language.
String mealTypeLabel(BuildContext context, LookupItem t) => mealName(context, t.name);

/// `ID 24 · ••4251`, or `ID 24` without a phone number.
String memberIdentity(BuildContext context, int userId, String? phone) {
  final digits = asciiDigits(phone ?? '').replaceAll(RegExp(r'\D'), '');
  final id = formatCount(userId);
  if (digits.length < 4) return context.l10n.memberIdOnly(id);
  return context.l10n.memberIdPhone(id, _localDigits(digits.substring(digits.length - 4)));
}

String _localDigits(String ascii) =>
    isBangla ? String.fromCharCodes(ascii.runes.map((r) => r >= 0x30 && r <= 0x39 ? r - 0x30 + 0x09E6 : r)) : ascii;

/// `11:40 AM` in Dhaka time, in Bangla digits when Bangla is shown and its date data is loaded.
String _shortTime(DateTime instantUtc) {
  var locale = 'en_US';
  try {
    if (isBangla && DateFormat.localeExists('bn')) locale = 'bn';
  } catch (_) {}
  return DateFormat.jm(locale).format(DhakaClock.toDhaka(instantUtc));
}

enum _Filter { all, notEntered, pending, changed }

/// Admin: enter every member's meals for one day in one pass, then review and save them together.
///
/// Each member is one row with a number box per meal the hostel serves, so the whole day is
/// entered on one screen. Edits stay here until the admin confirms them in the review sheet.
/// Each saved change is one meal request call: add, change or cancel
/// the member's added meals. Fixed meals are shown but never changed here.
class MealEntryScreen extends ConsumerStatefulWidget {
  const MealEntryScreen({super.key, required this.hostelId, this.initialDate});

  final int hostelId;

  /// For tests and deep links; defaults to today in Dhaka.
  final DateTime? initialDate;

  @override
  ConsumerState<MealEntryScreen> createState() => _MealEntryScreenState();
}

class _MealEntryScreenState extends ConsumerState<MealEntryScreen> {
  late DateTime _date = widget.initialDate ?? DhakaClock().today();
  final Map<SlotKey, double> _edits = {};
  Map<SlotKey, String> _failed = {};
  final Set<SlotKey> _deciding = {};
  String _search = '';
  _Filter _filter = _Filter.all;
  bool _saving = false;

  MealEntryQuery get _query => (hostelId: widget.hostelId, date: _date);

  int _changeCount(MealEntryBoard? board) => board?.changes(_edits).length ?? 0;

  void _setQuantity(MealSlot slot, double value) {
    final v = normalizeQuantity(value);
    setState(() {
      if (v == slot.added) {
        _edits.remove(slot.key);
      } else {
        _edits[slot.key] = v;
      }
      _failed.remove(slot.key);
    });
  }

  void _shiftDate(int days, MealEntryBoard? board) => _changeDate(_date.add(Duration(days: days)), board);

  void _changeDate(DateTime date, MealEntryBoard? board) {
    if (_changeCount(board) > 0) {
      showSnack(context, context.l10n.saveBeforeDateChange, error: true);
      return;
    }
    setState(() {
      _date = DateTime(date.year, date.month, date.day);
      _edits.clear();
      _failed = {};
    });
  }

  Future<void> _pickDate(MealEntryBoard? board) async {
    final today = DhakaClock().today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _date.isBefore(DateTime(2000)) ? _date : DateTime(2000),
      lastDate: _date.isAfter(today.add(const Duration(days: 92))) ? _date : today.add(const Duration(days: 92)),
    );
    if (picked != null && mounted) _changeDate(picked, board);
  }

  Future<void> _discard() async {
    final ok = await confirmDialog(
      context,
      title: context.l10n.discardChangesTitle,
      message: context.l10n.discardChangesMessage(formatCount(_edits.length)),
      confirmLabel: context.l10n.discard,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() {
      _edits.clear();
      _failed = {};
    });
    showSnack(context, context.l10n.changesDiscarded);
  }

  Future<void> _decide(MealSlot slot, {required bool approve}) async {
    final request = slot.request;
    if (request == null || _deciding.contains(slot.key)) return;
    setState(() => _deciding.add(slot.key));
    final repo = ref.read(mealsRepositoryProvider);
    try {
      if (approve) {
        await repo.approve(widget.hostelId, request.id);
      } else {
        await repo.reject(widget.hostelId, request.id);
      }
      if (!mounted) return;
      showSnack(
        context,
        approve
            ? context.l10n.mealApprovedFor(slot.member.name, formatQuantity(request.quantity))
            : context.l10n.mealRejectedFor(slot.member.name),
      );
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.userMessage, error: true);
    } finally {
      await _reload();
      if (mounted) setState(() => _deciding.remove(slot.key));
    }
  }

  /// Refetches the day (and everything else a meal change affects) and waits for it.
  Future<void> _reload() async {
    if (!mounted) return;
    refreshAfterWrite(ref);
    try {
      await ref.read(mealEntryBoardProvider(_query).future);
    } catch (_) {
      // The screen shows the load error itself.
    }
  }

  Future<void> _review(MealEntryBoard board, List<LookupItem> types) async {
    final changes = board.changes(_edits);
    if (changes.isEmpty || _saving) return;
    final repo = ref.read(mealsRepositoryProvider);
    final result = await showModalBottomSheet<MealEntrySaveResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      showDragHandle: true,
      builder: (_) => _ReviewSheet(
        date: _date,
        changes: changes,
        types: types,
        onConfirm: () => saveMealEntryChanges(repo, hostelId: widget.hostelId, date: _date, changes: changes),
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _saving = true);
    await _reload();
    if (!mounted) return;
    setState(() {
      _saving = false;
      for (final k in result.saved) {
        _edits.remove(k);
      }
      _failed = Map.of(result.failed);
    });
    showSnack(
      context,
      result.allSaved
          ? context.l10n.mealsSaved(formatCount(result.saved.length))
          : context.l10n.mealsPartlySaved(formatCount(result.saved.length), formatCount(result.failed.length)),
      error: !result.allSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = ref.watch(mealEntryBoardProvider(_query));
    final loaded = data.value;
    final board = loaded?.board;
    final changeCount = _changeCount(board);

    return PopScope(
      canPop: changeCount == 0 && !_saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _saving) return;
        final leave = await confirmDialog(
          context,
          title: l.discardChangesTitle,
          message: l.discardChangesMessage(formatCount(changeCount)),
          confirmLabel: l.discard,
          destructive: true,
        );
        if (leave && context.mounted) {
          setState(_edits.clear);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.dailyMealEntry)),
        bottomNavigationBar: _ActionBar(
          changeCount: changeCount,
          saving: _saving,
          onDiscard: changeCount == 0 || _saving ? null : _discard,
          onReview: changeCount == 0 || _saving || loaded == null ? null : () => _review(loaded.board, loaded.types),
        ),
        body: Column(
          children: [
            _DateBar(
              date: _date,
              onPrevious: () => _shiftDate(-1, board),
              onNext: () => _shiftDate(1, board),
              onPick: () => _pickDate(board),
            ),
            Expanded(
              child: AsyncValueView(
                value: data,
                onRetry: () => ref.invalidate(mealEntryBoardProvider(_query)),
                loading: (_) => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: Space.page),
                  child: SkeletonRows(count: 6),
                ),
                data: (d) => _buildBoard(context, d.board, d.types),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(BuildContext context, MealEntryBoard board, List<LookupItem> types) {
    final l = context.l10n;
    final p = context.palette;
    if (types.isEmpty) {
      return ScrollableFill(
        child: EmptyView(icon: Icons.no_meals_outlined, title: l.noMealTypes),
      );
    }
    if (board.members.isEmpty) {
      return ScrollableFill(
        child: EmptyView(icon: Icons.group_outlined, title: l.noActiveMembersYet),
      );
    }
    double valueOf(MealSlot s) => s.isPending ? 0 : (_edits[s.key] ?? s.added);
    bool isChanged(MealSlot s) => !s.isPending && _edits.containsKey(s.key) && _edits[s.key] != s.added;
    // Saved data only: a row stays under "Not entered" while its meals are typed, until saved.
    bool slotEmpty(MealSlot s) => !s.isPending && s.fixed == 0 && s.added == 0;

    final rows = {for (final m in board.members) m.userId: board.forMember(m.userId)};
    bool notEntered(int userId) => rows[userId]!.every(slotEmpty);
    bool waiting(int userId) => rows[userId]!.any((s) => s.isPending);
    bool changed(int userId) => rows[userId]!.any(isChanged);

    final counts = {
      _Filter.all: board.members.length,
      _Filter.notEntered: board.members.where((m) => notEntered(m.userId)).length,
      _Filter.pending: board.members.where((m) => waiting(m.userId)).length,
      _Filter.changed: board.members.where((m) => changed(m.userId)).length,
    };
    final q = asciiDigits(_search.trim().toLowerCase());
    final visible = board.members.where((m) {
      if (q.isNotEmpty) {
        final phone = asciiDigits(m.phone ?? '');
        final hit = m.name.toLowerCase().contains(q) || '${m.userId}'.contains(q) || phone.contains(q);
        if (!hit) return false;
      }
      return switch (_filter) {
        _Filter.all => true,
        _Filter.notEntered => notEntered(m.userId),
        _Filter.pending => waiting(m.userId),
        _Filter.changed => changed(m.userId),
      };
    }).toList();
    final totals = [
      for (final t in types)
        '${mealTypeLabel(context, t)} ${formatQuantity(
          board.forType(t.id).fold<double>(0, (sum, s) => sum + s.fixed + valueOf(s)),
        )}',
    ].join(' · ');
    final withMeals = board.members.where((m) => rows[m.userId]!.any((s) => s.fixed + valueOf(s) > 0)).length;

    final header = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.x2, Space.page, 0),
        child: TextField(
          onChanged: (v) => setState(() => _search = v),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: l.searchMemberHint,
          ),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(Space.page, Space.x2, Space.page, 0),
        child: Row(
          children: [
            for (final f in _Filter.values) ...[
              ChoiceChip(
                label: Text(switch (f) {
                  _Filter.all => l.filterAll(formatCount(counts[f]!)),
                  _Filter.notEntered => l.filterNotEntered(formatCount(counts[f]!)),
                  _Filter.pending => l.filterPending(formatCount(counts[f]!)),
                  _Filter.changed => l.filterChanged(formatCount(counts[f]!)),
                }),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
              const SizedBox(width: Space.x2),
            ],
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.x3, Space.page, Space.x2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(totals, style: AppType.bodyStrong.tabular.copyWith(color: p.textPrimary)),
            Text(
              l.membersWithMeals(formatCount(withMeals), formatCount(board.members.length)),
              style: AppType.secondary.copyWith(color: p.textSecondary),
            ),
          ],
        ),
      ),
      const Divider(height: 1),
    ];

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: Space.x6),
        itemCount: header.length + (visible.isEmpty ? 1 : visible.length),
        itemBuilder: (context, i) {
          if (i < header.length) return header[i];
          if (visible.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(Space.x8),
              child: Text(
                l.noMembersMatch,
                textAlign: TextAlign.center,
                style: AppType.body.copyWith(color: p.textSecondary),
              ),
            );
          }
          final m = visible[i - header.length];
          return _MemberRow(
            key: ValueKey(m.userId),
            slots: rows[m.userId]!,
            types: types,
            valueOf: valueOf,
            isChanged: isChanged,
            notEntered: notEntered(m.userId),
            failed: _failed,
            deciding: _deciding,
            enabled: !_saving,
            onChanged: _setQuantity,
            onOpenWaiting: _openWaiting,
          );
        },
      ),
    );
  }

  /// A member's own request: show it and let the admin approve or reject it.
  Future<void> _openWaiting(MealSlot slot, String mealLabel) async {
    if (_deciding.contains(slot.key) || _saving) return;
    final approve = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.pendingMealTitle(slot.member.name, mealLabel)),
        content: _PendingBox(
          slot: slot,
          deciding: false,
          onApprove: () => Navigator.of(ctx).pop(true),
          onReject: () => Navigator.of(ctx).pop(false),
        ),
      ),
    );
    if (approve == null || !mounted) return;
    await _decide(slot, approve: approve);
  }
}

class _DateBar extends StatelessWidget {
  const _DateBar({required this.date, required this.onPrevious, required this.onNext, required this.onPick});

  final DateTime date;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final today = DhakaClock().today();
    final isToday = date == today;
    final label = '${formatRelativeDay(date, today)}${isToday ? ', ${formatDayMonth(date)}' : ''}';
    return Material(
      color: p.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.x2, Space.x1, Space.x2, Space.x2),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: onPrevious,
                  tooltip: context.l10n.previousDay,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: InkWell(
                    onTap: onPick,
                    borderRadius: BorderRadius.circular(Radii.sm),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: kTouchTarget),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isToday ? p.primarySoft : p.pendingSoft,
                        borderRadius: BorderRadius.circular(Radii.sm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 18, color: isToday ? p.primary : p.pending),
                          const SizedBox(width: Space.x2),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.bodyStrong.copyWith(color: isToday ? p.primary : p.pending),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onNext,
                  tooltip: context.l10n.nextDay,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            if (!isToday)
              Padding(
                padding: const EdgeInsets.only(top: Space.x1),
                child: Text(
                  context.l10n.notTodayWarning(formatDate(date)),
                  textAlign: TextAlign.center,
                  style: AppType.caption.copyWith(color: p.pending),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One member: name and ID, then per meal its name and − [number] + (or a waiting request).
class _MemberRow extends StatelessWidget {
  const _MemberRow({
    super.key,
    required this.slots,
    required this.types,
    required this.valueOf,
    required this.isChanged,
    required this.notEntered,
    required this.failed,
    required this.deciding,
    required this.enabled,
    required this.onChanged,
    required this.onOpenWaiting,
  });

  /// This member's slots, in the same order as [types].
  final List<MealSlot> slots;
  final List<LookupItem> types;
  final double Function(MealSlot) valueOf;
  final bool Function(MealSlot) isChanged;
  final bool notEntered;
  final Map<SlotKey, String> failed;
  final Set<SlotKey> deciding;
  final bool enabled;
  final void Function(MealSlot slot, double value) onChanged;
  final void Function(MealSlot slot, String mealLabel) onOpenWaiting;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final member = slots.first.member;
    final labels = [for (final t in types) mealTypeLabel(context, t)];
    final errors = [
      for (var i = 0; i < slots.length; i++)
        if (failed[slots[i].key] != null) '${labels[i]}: ${failed[slots[i].key]}',
    ];
    final anyChanged = slots.any(isChanged);
    final background = errors.isNotEmpty
        ? p.errorSoft
        : anyChanged
        ? p.success.withValues(alpha: 0.09)
        : null;

    return Container(
      // Never null: a null colour drops the ColoredBox, which rebuilds the boxes and loses focus.
      color: background ?? Colors.transparent,
      padding: const EdgeInsets.fromLTRB(Space.page, Space.x3, Space.x3, Space.x3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.bodyStrong.copyWith(color: p.textPrimary, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      memberIdentity(context, member.userId, member.phone),
                      style: AppType.secondary.tabular.copyWith(color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              if (notEntered) ...[
                const SizedBox(width: Space.x2),
                _Tag(l.slotNotEntered, color: p.textSecondary),
              ],
            ],
          ),
          const SizedBox(height: Space.x2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < slots.length; i++) ...[
                if (i > 0) const SizedBox(width: Space.x2),
                Expanded(
                  child: Column(
                    key: ValueKey('entry-${member.userId}-${slots[i].mealTypeId}'),
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          style: AppType.caption.copyWith(color: p.textSecondary, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 2),
                      _slotBox(context, slots[i], labels[i]),
                    ],
                  ),
                ),
              ],
            ],
          ),
          for (final e in errors) ...[
            const SizedBox(height: Space.x1),
            Text(e, style: AppType.caption.copyWith(color: p.error)),
          ],
        ],
      ),
    );
  }

  Widget _slotBox(BuildContext context, MealSlot s, String label) {
    final l = context.l10n;
    final p = context.palette;
    if (s.isPending) {
      return _WaitingBox(
        slot: s,
        mealLabel: label,
        deciding: deciding.contains(s.key),
        onTap: enabled ? () => onOpenWaiting(s, label) : null,
      );
    }
    final value = valueOf(s);
    // Off the focus path, so the keyboard's Next goes box to box.
    Widget step(IconData icon, String tip, VoidCallback? onPressed) => ExcludeFocus(
      child: IconButton(
        onPressed: enabled ? onPressed : null,
        tooltip: tip,
        icon: Icon(icon, size: 20),
        padding: EdgeInsets.zero,
        // shrinkWrap: without it Material pads the button to 40 dp and squeezes the number box.
        style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
        constraints: const BoxConstraints.tightFor(width: 32, height: kTouchTarget),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            step(
              Icons.remove_rounded,
              l.oneMealLess(s.member.name, label),
              value > 0 ? () => onChanged(s, value >= 1 ? value - 1 : 0) : null,
            ),
            Expanded(
              child: _QuantityField(
                value: value,
                enabled: enabled,
                highlight: failed.containsKey(s.key)
                    ? p.error
                    : isChanged(s)
                    ? p.success
                    : null,
                semanticLabel: l.mealQuantityFor(s.member.name, label),
                onChanged: (v) => onChanged(s, v),
              ),
            ),
            step(
              Icons.add_rounded,
              l.oneMealMore(s.member.name, label),
              value + 1 <= maxMealQuantity ? () => onChanged(s, value + 1) : null,
            ),
          ],
        ),
        if (s.fixed > 0)
          Tooltip(
            message: l.slotFixed(formatQuantity(s.fixed)),
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.push_pin_outlined, size: 12, color: p.primary),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      formatQuantity(s.fixed),
                      maxLines: 1,
                      style: AppType.caption.tabular.copyWith(color: p.primary, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A member's request waiting for the admin, in its meal's column. Tap to approve or reject.
class _WaitingBox extends StatelessWidget {
  const _WaitingBox({required this.slot, required this.mealLabel, required this.deciding, required this.onTap});

  final MealSlot slot;
  final String mealLabel;
  final bool deciding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final tap = deciding ? null : onTap;
    return Semantics(
      container: true,
      button: true,
      label:
          '${slot.member.name}, $mealLabel: ${l.waitingShort}, '
          '${l.requestedMeals(formatQuantity(slot.request!.quantity))}',
      onTap: tap,
      excludeSemantics: true,
      child: Material(
        color: p.pendingSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: p.pending.withValues(alpha: 0.5), width: 1.5),
        ),
        child: InkWell(
          onTap: tap,
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(Radii.md),
          child: SizedBox(
            height: kTouchTarget,
            child: Center(
              child: deciding
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.hourglass_top_rounded, size: 14, color: p.pending),
                          Text(
                            formatQuantity(slot.request!.quantity),
                            style: AppType.bodyStrong.tabular.copyWith(color: p.pending, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingBox extends StatelessWidget {
  const _PendingBox({required this.slot, required this.deciding, required this.onApprove, required this.onReject});

  final MealSlot slot;
  final bool deciding;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final r = slot.request!;
    final time = _shortTime(r.requestedAt);
    return Container(
      padding: const EdgeInsets.all(Space.x3),
      decoration: BoxDecoration(
        color: p.pendingSoft,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: p.pending.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: Space.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.requestedMeals(formatQuantity(r.quantity)),
                style: AppType.bodyStrong.copyWith(color: p.pending, fontWeight: FontWeight.w700),
              ),
              Text(l.requestedAt(time), style: AppType.caption.copyWith(color: p.pending)),
            ],
          ),
          const SizedBox(height: Space.x2),
          if (deciding)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(Space.x2),
                child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.2)),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.error,
                      side: BorderSide(color: p.error.withValues(alpha: 0.4)),
                    ),
                    child: Text(l.reject, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: Space.x2),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: onApprove,
                    child: Text(l.approve, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A small numeric field that shows [value] and reports what is typed. While it has focus the
/// typed text is kept as is ("1." stays "1."); it is tidied when focus leaves.
class _QuantityField extends StatefulWidget {
  const _QuantityField({
    required this.value,
    required this.enabled,
    required this.semanticLabel,
    required this.onChanged,
    this.highlight,
  });

  final double value;
  final bool enabled;
  final String semanticLabel;
  final ValueChanged<double> onChanged;
  final Color? highlight;

  @override
  State<_QuantityField> createState() => _QuantityFieldState();
}

class _QuantityFieldState extends State<_QuantityField> {
  late final TextEditingController _controller = TextEditingController(text: formatQuantity(widget.value));
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _controller.text = formatQuantity(widget.value);
    });
  }

  @override
  void didUpdateWidget(_QuantityField old) {
    super.didUpdateWidget(old);
    final typed = parseQuantity(_controller.text);
    if (typed != widget.value && !(_focus.hasFocus && typed == null)) {
      _controller.text = formatQuantity(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.md),
      borderSide: BorderSide(color: widget.highlight ?? p.divider, width: widget.highlight == null ? 1 : 1.5),
    );
    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        enabled: widget.enabled,
        textAlign: TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9০-৯.]')), LengthLimitingTextInputFormatter(5)],
        style: AppType.bodyStrong.tabular.copyWith(color: p.textPrimary, fontSize: 17, fontWeight: FontWeight.w800),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: Space.x3),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(borderSide: BorderSide(color: p.primary, width: 2)),
        ),
        onChanged: (t) {
          final v = parseQuantity(t);
          if (v != null) widget.onChanged(v);
        },
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Space.x2, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(Radii.sm),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 3)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.caption.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.changeCount, required this.saving, required this.onDiscard, required this.onReview});

  final int changeCount;
  final bool saving;
  final VoidCallback? onDiscard;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.x3, Space.page, Space.x3),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: OutlinedButton(onPressed: onDiscard, child: Text(l.discard)),
              ),
              const SizedBox(width: Space.x3),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: FilledButton(
                    onPressed: onReview,
                    child: Text(
                      saving
                          ? l.saving
                          : changeCount == 0
                          ? l.noChanges
                          : l.reviewChanges(formatCount(changeCount)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lists only the changed rows, with names, IDs, the date and the meal type, before anything is
/// sent. While saving it cannot be closed and the buttons are locked, so a double tap sends nothing twice.
class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.date, required this.changes, required this.types, required this.onConfirm});

  final DateTime date;
  final List<MealEntryChange> changes;
  final List<LookupItem> types;
  final Future<MealEntrySaveResult> Function() onConfirm;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  bool _busy = false;

  Future<void> _confirm() async {
    if (_busy) return;
    setState(() => _busy = true);
    MealEntrySaveResult result;
    try {
      result = await widget.onConfirm();
    } catch (_) {
      final message = ApiException(kind: ApiErrorKind.unknown).userMessage;
      result = MealEntrySaveResult(saved: const [], failed: {for (final c in widget.changes) c.key: message});
    }
    if (mounted) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final today = DhakaClock().today();
    final groups = [for (final t in widget.types) (t, widget.changes.where((c) => c.slot.mealTypeId == t.id).toList())]
        .where((g) => g.$2.isNotEmpty);

    return PopScope(
      canPop: !_busy,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.reviewTitle, style: AppType.title.copyWith(color: p.textPrimary)),
              const SizedBox(height: Space.x1),
              Text(l.reviewSubtitle, style: AppType.secondary.copyWith(color: p.textSecondary)),
              const SizedBox(height: Space.x3),
              Wrap(
                spacing: Space.x2,
                runSpacing: Space.x2,
                children: [
                  _Tag(
                    '${formatRelativeDay(widget.date, today)} · ${formatDate(widget.date)}',
                    color: widget.date == today ? p.primary : p.pending,
                    icon: Icons.calendar_today_outlined,
                  ),
                  _Tag(l.changeCount(formatCount(widget.changes.length)), color: p.textSecondary),
                ],
              ),
              const SizedBox(height: Space.x3),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final (type, items) in groups) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: Space.x2, bottom: Space.x1),
                        child: Text(
                          '${mealTypeLabel(context, type)} · ${formatCount(items.length)}',
                          style: AppType.label.copyWith(color: p.textSecondary, fontWeight: FontWeight.w700),
                        ),
                      ),
                      for (final c in items) _ReviewRow(change: c, typeName: mealTypeLabel(context, type)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Space.x3),
              Row(
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 52),
                      child: OutlinedButton(
                        onPressed: _busy ? null : () => Navigator.of(context).pop(),
                        child: Text(l.editAgain, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.x3),
                  Expanded(
                    flex: 3,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 52),
                      child: FilledButton(
                        onPressed: _busy ? null : _confirm,
                        child: _busy
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2.2, color: p.textSecondary),
                                  ),
                                  const SizedBox(width: Space.x2),
                                  Flexible(child: Text(l.saving, maxLines: 1, overflow: TextOverflow.ellipsis)),
                                ],
                              )
                            : Text(l.confirmAndSave, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.change, required this.typeName});

  final MealEntryChange change;
  final String typeName;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final c = change;
    final m = c.slot.member;
    final caption = [
      memberIdentity(context, m.userId, m.phone),
      typeName,
      if (c.slot.fixed > 0) context.l10n.plusFixed(formatQuantity(c.slot.fixed)),
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: Space.x2),
      padding: const EdgeInsets.all(Space.x3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: p.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.bodyStrong.copyWith(color: p.textPrimary, fontWeight: FontWeight.w700),
                ),
                Text(caption, style: AppType.caption.copyWith(color: p.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: Space.x2),
          Text(formatQuantity(c.from), style: AppType.bodyStrong.tabular.copyWith(color: p.textSecondary)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.x1),
            child: Icon(Icons.arrow_forward_rounded, size: 16, color: p.textSecondary),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 36),
            padding: const EdgeInsets.symmetric(horizontal: Space.x2, vertical: Space.x1),
            decoration: BoxDecoration(
              color: p.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Text(
              formatQuantity(c.to),
              textAlign: TextAlign.center,
              style: AppType.heading.tabular.copyWith(color: p.success, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
