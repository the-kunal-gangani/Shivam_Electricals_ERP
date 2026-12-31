import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';
import 'package:shivam_electricals/features/payments/data/models/payment.dart';
import 'package:shivam_electricals/features/payments/data/payment_repository.dart';

class PaymentListController extends BaseController {
  PaymentListController(this._payments);

  final PaymentRepository _payments;

  final RxnString statusFilter = RxnString();
  final RxList<Payment> items = <Payment>[].obs;
  final RxBool loadingMore = false.obs;
  final ScrollController scroll = ScrollController();

  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;

  @override
  void onInit() {
    super.onInit();
    ever<String?>(statusFilter, (_) => reload());
    scroll.addListener(_onScroll);
    reload();
  }

  Future<void> reload() {
    final id = ++_requestId;
    return load(() async {
      final result = await _payments.list(status: statusFilter.value, page: 1);
      if (id != _requestId) return;
      _page = 1;
      _hasMore = result.hasMore;
      items.assignAll(result.items);
    }, isEmpty: () => items.isEmpty);
  }

  void _onScroll() {
    if (!scroll.hasClients) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 300) {
      loadMore();
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || loadingMore.value || status.value != ViewStatus.success) {
      return;
    }
    loadingMore.value = true;
    final id = _requestId;
    try {
      final result = await _payments.list(
        status: statusFilter.value,
        page: _page + 1,
      );
      if (id != _requestId) return;
      _page += 1;
      _hasMore = result.hasMore;
      items.addAll(result.items);
    } catch (error) {
      AppToast.error(messageOf(error));
    } finally {
      loadingMore.value = false;
    }
  }

  void setStatus(String? value) => statusFilter.value = value;

  Future<void> open(Payment payment) async {
    await Get.toNamed<void>(AppRoutes.paymentDetailFor(payment.id));
    await reload();
  }

  Future<void> recordNew() async {
    final dealer = await Get.toNamed<Dealer>(AppRoutes.dealerPicker);
    if (dealer == null) return;
    await Get.toNamed<void>(
      AppRoutes.recordPaymentFor(dealer.id),
      arguments: dealer,
    );
    await reload();
  }

  @override
  void onClose() {
    scroll.dispose();
    super.onClose();
  }
}
