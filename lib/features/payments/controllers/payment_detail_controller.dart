import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';
import 'package:shivam_electricals/features/payments/data/models/payment.dart';
import 'package:shivam_electricals/features/payments/data/payment_repository.dart';
import 'package:shivam_electricals/features/payments/pdf/receipt_pdf.dart';

class PaymentDetailController extends BaseController {
  PaymentDetailController(this._payments, this._session);

  final PaymentRepository _payments;
  final SessionService _session;

  final Rxn<Payment> payment = Rxn<Payment>();
  final RxnDouble dealerBalance = RxnDouble();

  bool overpaid = false;
  late final String paymentId;
  BillShop? _shop;

  bool get canVoid => _session.isAdmin && (payment.value?.isVoid == false);

  @override
  void onInit() {
    super.onInit();
    paymentId = Get.parameters['id'] ?? '';
    final args = Get.arguments;
    if (args is PaymentResult) {
      payment.value = args.payment;
      dealerBalance.value = args.dealerBalance;
      overpaid = args.overpaid;
      status.value = ViewStatus.success;
    } else {
      reload();
    }
  }

  Future<void> reload() {
    return load(() async {
      payment.value = await _payments.get(paymentId);
    });
  }

  Future<Uint8List> _pdf() async {
    _shop ??= await _payments.shop();
    return buildReceiptPdf(payment.value!, _shop);
  }

  String get _fileName =>
      '${(payment.value?.receiptNo ?? 'receipt').replaceAll('/', '-')}.pdf';

  Future<void> sharePdf() async {
    await perform<bool>(() async {
      await Printing.sharePdf(bytes: await _pdf(), filename: _fileName);
      return true;
    });
  }

  Future<void> printPdf() async {
    await perform<bool>(() async {
      final bytes = await _pdf();
      await Printing.layoutPdf(onLayout: (_) async => bytes, name: _fileName);
      return true;
    });
  }

  Future<void> voidPayment(String reason) async {
    final result = await perform<PaymentResult>(
      () => _payments.voidPayment(paymentId, reason),
      successMessage: 'Payment voided',
    );
    if (result == null) return;
    payment.value = result.payment;
    dealerBalance.value = result.dealerBalance;
    overpaid = false;
  }
}
