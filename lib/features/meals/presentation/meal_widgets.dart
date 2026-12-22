import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/validators.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/rows.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/common/refresh.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:hostel_meal/core/l10n.dart';

Color statusColor(BuildContext context, MealRequestStatus s) {
  final p = context.palette;
  return switch (s) {
    MealRequestStatus.pending => p.pending,
    MealRequestStatus.approved => p.success,
    MealRequestStatus.rejected => p.error,
    MealRequestStatus.cancelled => p.textSecondary,
  };
}

/// One meal request as a ledger row: meal (and member), status, quantity.
/// Tapping opens the actions the user is allowed to take.
class MealRequestTile extends ConsumerWidget {
  const MealRequestTile({super.key, required this.hostelId, required this.request, this.showName = false});

  final int hostelId;
  final MealRequest request;
  final bool showName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final isAdmin = ref.watch(isHostelAdminProvider(hostelId));
    final userId = ref.watch(currentUserIdProvider);
    final perms = MealRequestPermissions.of(request, userId: userId, isAdmin: isAdmin, today: DhakaClock().today());
    final r = request;
    final inactive = r.status == MealRequestStatus.cancelled || r.status == MealRequestStatus.rejected;

    return InkWell(
      onTap: perms.any ? () => _showActions(context, ref, perms) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    showName ? r.userName : mealName(context, r.mealType),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body.copyWith(
                      color: inactive ? p.textSecondary : p.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: Space.x1),
                  Row(
                    children: [
                      Flexible(child: StatusChip(r.status.label, color: statusColor(context, r.status))),
                      if (showName) ...[
                        const SizedBox(width: Space.x2),
                        Flexible(
                          child: Text(
                            mealName(context, r.mealType),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.caption.copyWith(color: p.textSecondary),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.x3),
            Text(
              formatQuantity(r.quantity),
              style: AppType.bodyStrong.tabular.copyWith(
                color: inactive ? p.textTertiary : p.textPrimary,
                decoration: inactive ? TextDecoration.lineThrough : null,
              ),
            ),
            if (showName && perms.canDecide)
              IconButton(
                tooltip: context.l10n.approve,
                icon: Icon(Icons.check_circle_outline_rounded, color: p.success),
                onPressed: () => runMealAction(context, ref, hostelId, r, 'approve'),
              ),
            if (perms.any)
              IconButton(
                tooltip: context.l10n.actions,
                icon: Icon(Icons.more_vert_rounded, color: p.textSecondary),
                onPressed: () => _showActions(context, ref, perms),
              )
            else
              const SizedBox(width: kTouchTarget),
          ],
        ),
      ),
    );
  }

  Future<void> _showActions(BuildContext context, WidgetRef ref, MealRequestPermissions perms) async {
    final r = request;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) {
        final p = sheet.palette;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.x4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${mealName(context, r.mealType)}, ${formatQuantity(r.quantity)}',
                  style: AppType.heading.copyWith(color: p.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  [formatDate(r.mealDate), if (r.userName.isNotEmpty) r.userName].join(', '),
                  style: AppType.secondary.copyWith(color: p.textSecondary),
                ),
                const SizedBox(height: Space.x2),
                const Divider(),
                if (perms.canDecide) ...[
                  NavRow(
                    icon: Icons.check_rounded,
                    title: context.l10n.approve,
                    showChevron: false,
                    onTap: () => Navigator.of(sheet).pop('approve'),
                  ),
                  NavRow(
                    icon: Icons.block_rounded,
                    title: context.l10n.reject,
                    destructive: true,
                    showChevron: false,
                    onTap: () => Navigator.of(sheet).pop('reject'),
                  ),
                ],
                if (perms.canEdit)
                  NavRow(
                    icon: Icons.edit_outlined,
                    title: context.l10n.changeQuantity,
                    showChevron: false,
                    onTap: () => Navigator.of(sheet).pop('edit'),
                  ),
                if (perms.canCancel)
                  NavRow(
                    icon: Icons.close_rounded,
                    title: context.l10n.cancelMeal,
                    destructive: true,
                    onTap: () => Navigator.of(sheet).pop('cancel'),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (action != null && context.mounted) await runMealAction(context, ref, hostelId, r, action);
  }
}

/// Runs approve / reject / edit / cancel with confirmation and feedback.
Future<void> runMealAction(BuildContext context, WidgetRef ref, int hostelId, MealRequest r, String action) async {
  final repo = ref.read(mealsRepositoryProvider);
  final meal = '${mealName(context, r.mealType)} × ${formatQuantity(r.quantity)}';
  final what = r.userName.isEmpty
      ? context.l10n.mealOnDate(meal, formatDate(r.mealDate))
      : context.l10n.mealOnDateFor(meal, formatDate(r.mealDate), r.userName);
  try {
    switch (action) {
      case 'approve':
        if (!await confirmDialog(
          context,
          title: context.l10n.approveMealQ,
          message: what,
          confirmLabel: context.l10n.approve,
        )) {
          return;
        }
        await repo.approve(hostelId, r.id);
        if (context.mounted) showSnack(context, context.l10n.mealApproved);
      case 'reject':
        if (!await confirmDialog(
          context,
          title: context.l10n.rejectMealQ,
          message: what,
          confirmLabel: context.l10n.reject,
          destructive: true,
        )) {
          return;
        }
        await repo.reject(hostelId, r.id);
        if (context.mounted) showSnack(context, context.l10n.mealRejected);
      case 'cancel':
        if (!await confirmDialog(
          context,
          title: context.l10n.cancelMealQ,
          message: what,
          confirmLabel: context.l10n.cancelMeal,
          destructive: true,
        )) {
          return;
        }
        await repo.cancel(hostelId, r.id);
        if (context.mounted) showSnack(context, context.l10n.mealCancelled);
      case 'edit':
        final q = await askQuantity(context, initial: r.quantity);
        if (q == null) return;
        await repo.updateQuantity(hostelId, r.id, q);
        if (context.mounted) showSnack(context, context.l10n.quantityUpdated);
    }
    if (context.mounted) refreshAfterWrite(ref);
  } on ApiException catch (e) {
    if (context.mounted) showSnack(context, e.userMessage, error: true);
    if (context.mounted) refreshAfterWrite(ref);
  }
}

Future<double?> askQuantity(BuildContext context, {required double initial}) {
  final controller = TextEditingController(text: formatQuantity(initial));
  final formKey = GlobalKey<FormState>();
  return showDialog<double>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.changeQuantity),
      content: Form(
        key: formKey,
        child: QuantityField(controller: controller),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(Space.x4, 0, Space.x4, Space.x4),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: context.palette.textSecondary),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.of(context).pop(parseDecimal(controller.text));
          },
          child: Text(context.l10n.save),
        ),
      ],
    ),
  );
}

class RequestMealFab extends StatelessWidget {
  const RequestMealFab({super.key, required this.hostelId, required this.isAdmin});

  final int hostelId;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    heroTag: 'request-meal',
    onPressed: () => context.push('/h/$hostelId/meals/new'),
    icon: const Icon(Icons.add_rounded),
    label: Text(isAdmin ? context.l10n.requestMeal : context.l10n.askForMeal),
  );
}
