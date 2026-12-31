import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/dealers/data/dealer_repository.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';
import 'package:shivam_electricals/features/payments/data/models/payment.dart';
import 'package:shivam_electricals/features/payments/data/payment_repository.dart';

class RecordPaymentController extends BaseController {
  RecordPaymentController(this._payments, this._dealers, this._session);

  final PaymentRepository _payments;
  final DealerRepository _dealers;
  final SessionService _session;

  final Rxn<Dealer> dealer = Rxn<Dealer>();
  final RxString mode = 'cash'.obs;
  final Rxn<DateTime> receivedOn = Rxn<DateTime>();
  final RxDouble amountValue = 0.0.obs;
  final RxDouble discountValue = 0.0.obs;

  final formKey = GlobalKey<FormState>();
  final amount = TextEditingController();
  final discount = TextEditingController();
  final reference = TextEditingController();
  final note = TextEditingController();

  late final String dealerId;

  bool get isOwner => _session.isAdmin;
  bool get needsReference =>
      mode.value == 'upi' || mode.value == 'bank' || mode.value == 'cheque';
  double get due => dealer.value?.balance ?? 0;
  double get balanceAfter => due - amountValue.value - discountValue.value;

  @override
  void onInit() {
    super.onInit();
    dealerId = Get.parameters['dealerId'] ?? '';
    final args = Get.arguments;
    if (args is Dealer) {
      dealer.value = args;
      status.value = ViewStatus.success;
      _refreshQuietly();
    } else {
      reloadDealer();
    }
  }

  Future<void> reloadDealer() {
    return load(() async {
      dealer.value = await _dealers.get(dealerId);
    });
  }

  Future<void> _refreshQuietly() async {
    try {
      dealer.value = await _dealers.get(dealerId);
    } catch (_) {
      return;
    }
  }

  void onAmountChanged(String value) =>
      amountValue.value = double.tryParse(value.trim()) ?? 0;

  void onDiscountChanged(String value) =>
      discountValue.value = double.tryParse(value.trim()) ?? 0;

  void fillFullAmount() {
    if (due <= 0) return;
    final text = due == due.roundToDouble()
        ? due.round().toString()
        : due.toStringAsFixed(2);
    amount.text = text;
    amountValue.value = due;
  }

  String? validateAmount(String? value) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) return 'Enter the amount received';
    if ((parsed * 100 - (parsed * 100).round()).abs() > 1e-6) {
      return 'At most 2 decimals';
    }
    return null;
  }

  String? validateDiscount(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text);
    if (parsed == null || parsed < 0) return 'Enter a valid discount';
    if ((parsed * 100 - (parsed * 100).round()).abs() > 1e-6) {
      return 'At most 2 decimals';
    }
    final owedAfterPayment = (due - amountValue.value).clamp(
      0,
      double.infinity,
    );
    if (parsed > owedAfterPayment + 1e-9) return 'More than the dealer owes';
    return null;
  }

  Future<void> pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: receivedOn.value ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
    );
    if (picked != null) receivedOn.value = picked;
  }

  String _isoDay(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)}';
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final result = await perform<PaymentResult>(
      () => _payments.record(
        dealerId: dealerId,
        amount: double.parse(amount.text.trim()),
        discount: isOwner ? (double.tryParse(discount.text.trim()) ?? 0) : 0,
        mode: mode.value,
        reference: needsReference ? reference.text : null,
        note: note.text,
        receivedOn: isOwner && receivedOn.value != null
            ? _isoDay(receivedOn.value!)
            : null,
      ),
    );
    if (result == null) return;
    Get.offNamed<void>(
      AppRoutes.paymentDetailFor(result.payment.id),
      arguments: result,
    );
  }

  @override
  void onClose() {
    amount.dispose();
    discount.dispose();
    reference.dispose();
    note.dispose();
    super.onClose();
  }
}
