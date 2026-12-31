import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/features/billing/data/bill_repository.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';
import 'package:shivam_electricals/features/billing/data/models/cart_line.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';
import 'package:shivam_electricals/features/products/data/models/product_pick.dart';

class BillingController extends BaseController {
  BillingController(this._bills, this._session);

  final BillRepository _bills;
  final SessionService _session;

  final Rxn<Dealer> dealer = Rxn<Dealer>();
  final RxList<CartLine> lines = <CartLine>[].obs;
  final RxString billType = 'wholesale'.obs;
  final TextEditingController note = TextEditingController();

  bool get isOwner => _session.isAdmin;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Dealer) {
      dealer.value = args;
      billType.value = isOwner && args.defaultRate == 'retail'
          ? 'retail'
          : 'wholesale';
    }
  }

  bool get ratesHidden {
    final selected = dealer.value;
    return !isOwner && selected != null && !selected.billsAtWholesale;
  }

  bool get willBeDraft => ratesHidden;

  double? rateOf(CartLine line) {
    if (ratesHidden) return null;
    if (line.customRate != null) return line.customRate;
    if (!isOwner) return line.variant.wholesaleRate;
    return billType.value == 'retail'
        ? line.variant.retailRate
        : line.variant.wholesaleRate;
  }

  double get total {
    var sum = 0.0;
    for (final line in lines) {
      sum += line.qty * (rateOf(line) ?? 0);
    }
    return sum;
  }

  bool get hasMissingRate =>
      !willBeDraft && lines.any((line) => rateOf(line) == null);

  bool get crossesLimit {
    final selected = dealer.value;
    if (selected == null || willBeDraft) return false;
    return selected.balance + total > selected.creditLimit;
  }

  bool get blockedByLimit => crossesLimit && !isOwner;

  bool get canSubmit =>
      dealer.value != null &&
      lines.isNotEmpty &&
      !blockedByLimit &&
      !busy.value;

  Future<void> pickDealer() async {
    final picked = await Get.toNamed<Dealer>(AppRoutes.dealerPicker);
    if (picked == null) return;
    dealer.value = picked;
    billType.value = isOwner && picked.defaultRate == 'retail'
        ? 'retail'
        : 'wholesale';
  }

  Future<void> addItem() async {
    final pick = await Get.toNamed<ProductPick>(AppRoutes.productPicker);
    if (pick == null) return;
    final index = lines.indexWhere(
      (line) => line.variant.id == pick.variant.id,
    );
    if (index >= 0) {
      lines[index] = lines[index].copyWith(qty: lines[index].qty + 1);
    } else {
      lines.add(CartLine(product: pick.product, variant: pick.variant));
    }
  }

  void setQty(String variantId, int qty) {
    final index = lines.indexWhere((line) => line.variant.id == variantId);
    if (index < 0) return;
    lines[index] = lines[index].copyWith(qty: qty.clamp(1, 1000000));
  }

  void changeQty(String variantId, int delta) {
    final index = lines.indexWhere((line) => line.variant.id == variantId);
    if (index < 0) return;
    final next = lines[index].qty + delta;
    if (next < 1) return;
    lines[index] = lines[index].copyWith(qty: next);
  }

  void remove(String variantId) {
    lines.removeWhere((line) => line.variant.id == variantId);
  }

  void setRate(String variantId, double? rate) {
    if (!isOwner) return;
    final index = lines.indexWhere((line) => line.variant.id == variantId);
    if (index < 0) return;
    lines[index] = rate == null
        ? lines[index].copyWith(clearRate: true)
        : lines[index].copyWith(customRate: rate);
  }

  Future<bool> _confirm(Dealer selected) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text(willBeDraft ? 'Save draft?' : 'Create bill?'),
        content: Text(
          willBeDraft
              ? 'Draft for ${selected.name}. The owner will set the rates.'
              : '${selected.name}\n${lines.length} item(s), total ${formatRupees(total)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () => Get.back<bool>(result: true),
            child: Text(willBeDraft ? 'Save draft' : 'Create'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> submit() async {
    final selected = dealer.value;
    if (selected == null) {
      AppToast.error('Choose a dealer first.');
      return;
    }
    if (lines.isEmpty) {
      AppToast.error('Add at least one item.');
      return;
    }
    if (hasMissingRate) {
      AppToast.error('Set a rate for every item.');
      return;
    }
    if (blockedByLimit) {
      AppToast.error('Credit limit crossed. Ask the owner to make this bill.');
      return;
    }
    if (!await _confirm(selected)) return;

    final result = await perform<CreateBillResult>(
      () => _bills.create(
        dealerId: selected.id,
        lines: lines.toList(),
        billType: isOwner ? billType.value : 'wholesale',
        asDraft: willBeDraft,
        note: note.text,
        sendRates: isOwner,
      ),
    );
    if (result == null) return;

    if (result.convertedToDraft || result.bill.isDraft) {
      AppToast.success('Saved as draft. The owner will set the rates.');
    }
    Get.offNamed<void>(
      AppRoutes.billDetailFor(result.bill.id),
      arguments: result,
    );
  }

  @override
  void onClose() {
    note.dispose();
    super.onClose();
  }
}
