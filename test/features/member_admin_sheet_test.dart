import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/features/admin/presentation/member_admin_sheet.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _lock = "Another admin's role and access can't be changed here.";

void main() {
  Future<void> open(WidgetTester tester, HostelMember member) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          currentUserIdProvider.overrideWithValue(1),
          hostelDetailProvider.overrideWith(
            (ref, id) async => HostelDetail(
              id: id,
              name: 'H',
              fixedMealEnabled: false,
              fixedMealQuantity: 0,
              createdAt: DateTime.utc(2026),
              yourRole: 'admin',
            ),
          ),
          mealTypesProvider.overrideWith((ref) async => const [LookupItem(id: 2, name: 'Lunch', isActive: true)]),
        ],
        child: MaterialApp(
          supportedLocales: supportedAppLocales,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showMemberAdminSheet(context, 1, member),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  HostelMember member(int id, String role) =>
      HostelMember(userId: id, name: 'User $id', role: role, isActive: true, phone: '0171100000$id');

  bool roleLocked(WidgetTester tester) =>
      tester.widget<SegmentedButton<String>>(find.byType(SegmentedButton<String>)).onSelectionChanged == null;
  bool activeLocked(WidgetTester tester) => tester.widget<SwitchRow>(find.byType(SwitchRow)).onChanged == null;

  testWidgets('another admin: role and Active are locked, with the reason', (tester) async {
    await open(tester, member(2, 'admin'));
    expect(roleLocked(tester), isTrue);
    expect(activeLocked(tester), isTrue);
    expect(find.text(_lock), findsOneWidget);
  });

  testWidgets('a member can still be made admin', (tester) async {
    await open(tester, member(3, 'member'));
    expect(roleLocked(tester), isFalse);
    expect(activeLocked(tester), isFalse);
    expect(find.text(_lock), findsNothing);
  });

  testWidgets('your own role stays changeable', (tester) async {
    await open(tester, member(1, 'admin'));
    expect(roleLocked(tester), isFalse);
    expect(activeLocked(tester), isFalse);
    expect(find.text(_lock), findsNothing);
  });
}
