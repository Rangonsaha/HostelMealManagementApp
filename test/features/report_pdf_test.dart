import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/reports/domain/report_models.dart';
import 'package:hostel_meal/features/reports/presentation/report_pdf.dart';
import 'package:intl/intl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('PDF respects membership and renders Bengali tables across pages', () async {
    final previous = Intl.defaultLocale;
    addTearDown(() => Intl.defaultLocale = previous);
    Intl.defaultLocale = 'bn';
    for (final family in ['PlusJakartaSans', 'NotoSansBengali']) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$family-Regular.ttf'))).load();
    }
    final members = List.generate(
        22,
        (i) => BillingMember.fromJson({
              'userId': i + 1,
              'userName': i == 0 ? 'আব্দুল্লাহ' : 'Karim $i',
              'meals': 30,
              'foodCost': 1500,
              'nonFoodShare': 150,
              'payable': 1650,
              'paid': 1500,
              'balance': 150,
            }));
    List<ReportSection> sample(bool admin) => reportSections(currentL10n(),
            isAdmin: admin,
            userId: 1,
            billing: MonthlyBilling(
                year: 2026,
                month: 12,
                isPastPeriod: false,
                totals: const BillingTotals(
                    totalMeals: 660,
                    foodExpense: 33000,
                    mealRate: 50,
                    nonFoodExpense: 3300,
                    nonFoodSharerCount: 22,
                    nonFoodSharePerSharer: 150),
                members: members,
                foodCategories: [],
                roundingRule: '',
                warnings: [],
                limitations: []),
            expenses: const [
              CategoryTotal(categoryId: 1, categoryName: 'বাজার', totalAmount: 36300)
            ],
            meals: [
              for (final m in members)
                MealSummaryRow(userId: m.userId, userName: m.userName, mealType: 'Lunch', totalQuantity: 30)
            ],
            payments: [
              for (final m in members) PaymentSummaryRow(userId: m.userId, userName: m.userName, totalPaid: m.paid)
            ]);
    final personal = sample(false);
    expect(personal.toString(), isNot(contains('Karim')));
    expect(personal[1].rows.single.first, 'আব্দুল্লাহ');
    final all = sample(true);
    expect(all[1].rows.length, 22);
    final pdf = await buildReportPdf(title: 'গ্রিন হোস্টেল / ডিসেম্বর ২০২৬', sections: all);
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    if (const bool.fromEnvironment('REPORT_PREVIEW')) {
      await File('build/report-preview.pdf').writeAsBytes(pdf);
    }
  });
}
