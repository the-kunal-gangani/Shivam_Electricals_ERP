import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shivam_electricals/core/utils/date_format.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';
import 'package:shivam_electricals/features/payments/data/models/payment.dart';

Future<Uint8List> buildReceiptPdf(Payment payment, BillShop? shop) async {
  final document = pw.Document();
  final shopName = (shop?.name.isNotEmpty ?? false)
      ? shop!.name
      : 'Shivam Electricals';

  pw.Widget line(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(label, style: const pw.TextStyle(fontSize: 11)),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String rupees(double value) => 'Rs. ${formatRupees(value, symbol: false)}';

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a5,
      margin: const pw.EdgeInsets.all(28),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            shopName,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          if (shop != null && shop.address.isNotEmpty)
            pw.Text(shop.address, style: const pw.TextStyle(fontSize: 10)),
          if (shop != null && shop.phone.isNotEmpty)
            pw.Text(
              'Phone: ${shop.phone}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          pw.SizedBox(height: 12),
          pw.Divider(thickness: 0.8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'PAYMENT RECEIPT',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'No: ${payment.receiptNo}',
                style: const pw.TextStyle(fontSize: 11),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Date: ${formatDateTime(payment.receivedAt)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          if (payment.isVoid)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 6),
              child: pw.Text(
                'VOID',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.red,
                ),
              ),
            ),
          pw.SizedBox(height: 14),
          line('Received from', payment.dealerName, bold: true),
          if (payment.dealerPhone != null) line('Phone', payment.dealerPhone!),
          line('Amount received', rupees(payment.amount), bold: true),
          if (payment.discount > 0)
            line('Discount given', rupees(payment.discount)),
          if (payment.discount > 0)
            line('Total credited', rupees(payment.totalCredited)),
          line('Mode', payment.modeLabel),
          if (payment.reference != null) line('Reference', payment.reference!),
          if (payment.note != null) line('Note', payment.note!),
          pw.SizedBox(height: 10),
          pw.Divider(thickness: 0.5),
          line(
            'Balance after',
            payment.balanceAfter < 0
                ? '${rupees(payment.balanceAfter.abs())} advance'
                : rupees(payment.balanceAfter),
            bold: true,
          ),
          pw.Spacer(),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'For $shopName',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
        ],
      ),
    ),
  );

  return document.save();
}
