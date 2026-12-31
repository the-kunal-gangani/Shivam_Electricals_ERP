import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/billing/data/bill_repository.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';

class BillListController extends BaseController {
  BillListController(this._bills);

  final BillRepository _bills;

  final RxString query = ''.obs;
  final RxnString statusFilter = RxnString();
  final RxList<BillSummary> items = <BillSummary>[].obs;
  final RxBool loadingMore = false.obs;
  final ScrollController scroll = ScrollController();

  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;

  @override
  void onInit() {
    super.onInit();
    final initial = Get.arguments;
    if (initial is String) statusFilter.value = initial;
    debounce<String>(
      query,
      (_) => reload(),
      time: const Duration(milliseconds: 400),
    );
    ever<String?>(statusFilter, (_) => reload());
    scroll.addListener(_onScroll);
    reload();
  }

  Future<void> reload() {
    final id = ++_requestId;
    return load(() async {
      final result = await _bills.list(
        status: statusFilter.value,
        query: query.value,
        page: 1,
      );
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
      final result = await _bills.list(
        status: statusFilter.value,
        query: query.value,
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

  void setStatus(String? value) {
    statusFilter.value = value;
  }

  Future<void> open(BillSummary bill) async {
    await Get.toNamed<void>(AppRoutes.billDetailFor(bill.id));
    await reload();
  }

  Future<void> createNew() async {
    await Get.toNamed<void>(AppRoutes.newBill);
    await reload();
  }

  @override
  void onClose() {
    scroll.dispose();
    super.onClose();
  }
}
