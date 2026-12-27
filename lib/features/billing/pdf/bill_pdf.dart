import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shivam_electricals/core/utils/date_format.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';

Future<Uint8List> buildBillPdf(Bill bill, BillShop? shop) async {
  final document = pw.Document();
  final shopName = (shop?.name.isNotEmpty ?? false)
      ? shop!.name
      : 'Shivam Electricals';
  final title = (shop?.billTitle.isNotEmpty ?? false)
      ? shop!.billTitle
      : 'Bill';

  pw.Widget cell(
    String text, {
    bool bold = false,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  String money(double? value) => value?.toStringAsFixed(2) ?? '-';

  final header = pw.TableRow(
    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
    children: [
      cell('Sr', bold: true, align: pw.TextAlign.center),
      cell('Particulars', bold: true),
      cell('Qty', bold: true, align: pw.TextAlign.right),
      cell('Rate (Rs.)', bold: true, align: pw.TextAlign.right),
      cell('Amount (Rs.)', bold: true, align: pw.TextAlign.right),
    ],
  );

  final rows = <pw.TableRow>[
    for (var index = 0; index < bill.items.length; index++)
      pw.TableRow(
        children: [
          cell('${index + 1}', align: pw.TextAlign.center),
          cell(_particulars(bill.items[index])),
          cell('${bill.items[index].qty}', align: pw.TextAlign.right),
          cell(money(bill.items[index].rate), align: pw.TextAlign.right),
          cell(money(bill.items[index].amount), align: pw.TextAlign.right),
        ],
      ),
  ];

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      header: (context) => context.pageNumber == 1
          ? pw.SizedBox()
          : pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Text(
                '$shopName  -  ${bill.number} (continued)',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 8),
        ),
      ),
      build: (context) => [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    shopName,
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  if (shop != null && shop.address.isNotEmpty)
                    pw.Text(
                      shop.address,
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  if (shop != null && shop.phone.isNotEmpty)
                    pw.Text(
                      'Phone: ${shop.phone}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                ],
              ),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  title.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'No: ${bill.number}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.Text(
                  'Date: ${formatDateTime(bill.finalizedAt ?? bill.createdAt)}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        if (bill.isCancelled)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 8),
            child: pw.Text(
              'CANCELLED',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.red,
              ),
            ),
          ),
        pw.SizedBox(height: 10),
        pw.Divider(thickness: 0.8),
        pw.SizedBox(height: 6),
        pw.Text(
          'M/s. ${bill.dealer.name}',
          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
        ),
        if (bill.dealer.address != null || bill.dealer.city != null)
          pw.Text(
            [
              if (bill.dealer.address != null) bill.dealer.address!,
              if (bill.dealer.city != null) bill.dealer.city!,
            ].join(', '),
            style: const pw.TextStyle(fontSize: 10),
          ),
        if (bill.dealer.phone != null)
          pw.Text(
            'Phone: ${bill.dealer.phone}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(width: 0.5),
          columnWidths: const {
            0: pw.FixedColumnWidth(30),
            1: pw.FlexColumnWidth(),
            2: pw.FixedColumnWidth(42),
            3: pw.FixedColumnWidth(72),
            4: pw.FixedColumnWidth(82),
          },
          children: [header, ...rows],
        ),
        pw.SizedBox(height: 8),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.8)),
            child: pw.Text(
              'Total:  Rs. ${money(bill.total)}',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ),
        if (bill.note != null)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 8),
            child: pw.Text(
              'Note: ${bill.note}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
        pw.SizedBox(height: 40),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'For $shopName',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ),
      ],
    ),
  );

  return document.save();
}

String _particulars(BillItem item) {
  final label = item.variantLabel;
  final showLabel = label != null && label.isNotEmpty && label != 'Standard';
  return showLabel ? '${item.name} ($label)' : item.name;
}
