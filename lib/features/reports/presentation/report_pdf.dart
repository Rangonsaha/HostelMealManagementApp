import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';
import 'package:hostel_meal/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/reports/domain/report_models.dart';

typedef ReportSection = ({String heading, List<String> columns, List<List<String>> rows});

List<ReportSection> reportSections(
  AppLocalizations l, {
  required bool isAdmin,
  required int userId,
  required MonthlyBilling? billing,
  required List<CategoryTotal> expenses,
  required List<MealSummaryRow> meals,
  required List<PaymentSummaryRow> payments,
}) {
  bool visible(int id) => isAdmin || id == userId;
  final t = billing?.totals;
  final paid = payments.where((r) => visible(r.userId));
  final used = expenses.where((r) => r.totalAmount > 0);
  final booked = meals.where((r) => visible(r.userId));
  return [
    if (t != null)
      (
        heading: l.howRateIsSet,
        columns: [l.totalMeals, l.foodExpenses, l.mealRate, l.nonFoodExpenses, l.nonFoodShareEach],
        rows: [
          [
            formatQuantity(t.totalMeals),
            formatMoney(t.foodExpense),
            t.mealRate == null ? '-' : formatMoney(t.mealRate!),
            formatMoney(t.nonFoodExpense),
            t.nonFoodSharePerSharer == null ? '-' : formatMoney(t.nonFoodSharePerSharer!)
          ]
        ]
      ),
    (
      heading: isAdmin ? l.monthlyBill : l.myBill,
      columns: [l.member, l.meals, l.foodCost, l.nonFoodShare, l.payable, l.paid, l.due, l.advance],
      rows: [
        if (billing != null)
          for (final m in billing.members.where((m) => visible(m.userId)))
            [
              m.userName,
              formatQuantity(m.meals),
              formatMoney(m.foodCost),
              formatMoney(m.nonFoodShare),
              formatMoney(m.payable),
              formatMoney(m.paid),
              m.owes ? formatMoney(m.balance) : '-',
              m.hasCredit ? formatMoney(-m.balance) : '-'
            ],
      ]
    ),
    (
      heading: l.expensesByCategory,
      columns: [l.category, l.amount],
      rows: [
        for (final r in used) [r.categoryName, formatMoney(r.totalAmount)],
        if (used.isNotEmpty) [l.total, formatMoney(used.fold<double>(0, (a, r) => a + r.totalAmount))],
      ]
    ),
    (
      heading: isAdmin ? l.mealsByMember : l.myMeals,
      columns: [l.member, l.meal, l.quantity],
      rows: [
        for (final r in booked) [r.userName, localizedMealName(l, r.mealType), formatQuantity(r.totalQuantity)],
        if (booked.isNotEmpty) [l.total, '', formatQuantity(booked.fold<double>(0, (a, r) => a + r.totalQuantity))],
      ]
    ),
    (
      heading: isAdmin ? l.paymentsByMember : l.myPayments,
      columns: [l.member, l.paid],
      rows: [
        for (final r in paid) [r.userName, formatMoney(r.totalPaid)],
        if (paid.isNotEmpty) [l.total, formatMoney(paid.fold<double>(0, (a, r) => a + r.totalPaid))],
      ]
    ),
  ];
}

// Flutter shapes Bengali conjuncts with the same fonts used on screen.
// Keep plain Latin cells as searchable PDF text.
Future<pw.Widget> _label(String text, double size, bool bold) async {
  if (text.isEmpty) return pw.SizedBox();
  if (text.codeUnits.every((c) => c >= 32 && c < 127)) {
    return pw.Text(text,
        style: pw.TextStyle(fontSize: size, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal));
  }
  final painter = TextPainter(
    text: TextSpan(
        text: text,
        style: (bold ? AppType.bodyStrong : AppType.body).copyWith(fontSize: size, color: const Color(0xff172b27))),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: 500);
  const scale = 3;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale.toDouble());
  painter.paint(canvas, Offset.zero);
  final picture = recorder.endRecording();
  final width = painter.width;
  final height = painter.height;
  painter.dispose();
  final image = await picture.toImage((width * scale).ceil().clamp(1, 1500), (height * scale).ceil().clamp(1, 4096));
  picture.dispose();
  try {
    final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    return pw.Image(pw.MemoryImage(data.buffer.asUint8List()), width: width, height: height, fit: pw.BoxFit.contain);
  } finally {
    image.dispose();
  }
}

Future<Uint8List> buildReportPdf({required String title, required List<ReportSection> sections}) async {
  final doc = pw.Document(title: title, author: 'Meal Khata');
  final heading = await _label(title, 16, true);
  final content = <pw.Widget>[];
  const mint = PdfColor.fromInt(0xffe3efec);
  const green = PdfColor.fromInt(0xff146c5a);
  for (final section in sections) {
    content.add(pw.NewPage(freeSpace: 105));
    content.add(pw.Padding(
        padding: const pw.EdgeInsets.only(top: 12, bottom: 5), child: await _label(section.heading, 13, true)));
    final rows = <pw.TableRow>[];
    for (final cells in [
      section.columns,
      ...section.rows,
      if (section.rows.isEmpty) ['-']
    ]) {
      final header = rows.isEmpty;
      rows.add(pw.TableRow(
          repeat: header,
          decoration: pw.BoxDecoration(
              color: header
                  ? mint
                  : rows.length.isEven
                      ? PdfColors.grey100
                      : PdfColors.white),
          children: [
            for (final cell in cells)
              pw.Padding(padding: const pw.EdgeInsets.all(5), child: await _label(cell, 10, header)),
          ]));
    }
    content.add(pw.Table(
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      defaultColumnWidth: const pw.FlexColumnWidth(),
      columnWidths: {0: pw.FlexColumnWidth(section.columns.length > 5 ? 1.65 : 1)},
      children: rows,
    ));
  }
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4.landscape,
    margin: const pw.EdgeInsets.all(30),
    maxPages: 500,
    header: (_) =>
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [heading, pw.Divider(color: green)]),
    footer: (c) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
      pw.Text('Meal Khata', style: const pw.TextStyle(color: green)),
      pw.Text('${c.pageNumber} / ${c.pagesCount}'),
    ]),
    build: (_) => content,
  ));
  return doc.save();
}
