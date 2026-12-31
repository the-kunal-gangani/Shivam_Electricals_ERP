import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/session/permission.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/dealers/data/dealer_repository.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';
import 'package:shivam_electricals/features/dealers/data/models/ledger_entry.dart';

class DealerDetailController extends BaseController {
  DealerDetailController(this._dealers, this._session);

  final DealerRepository _dealers;
  final SessionService _session;

  final Rxn<Dealer> dealer = Rxn<Dealer>();
  final RxList<LedgerEntry> entries = <LedgerEntry>[].obs;
  final RxBool loadingMore = false.obs;
  final ScrollController scroll = ScrollController();

  late final String dealerId;
  int _page = 1;
  bool _hasMore = false;

  bool get isOwner => _session.isAdmin;
  bool get canPay => _session.can(Permission.recordPayments);
  bool get canBill =>
      _session.can(Permission.createWholesaleBill) ||
      _session.can(Permission.createDraftBill);

  @override
  void onInit() {
    super.onInit();
    dealerId = Get.parameters['id'] ?? '';
    scroll.addListener(_onScroll);
    reload();
  }

  Future<void> reload() {
    return load(() async {
      dealer.value = await _dealers.get(dealerId);
      if (isOwner) {
        final result = await _dealers.ledger(dealerId, page: 1);
        _page = 1;
        _hasMore = result.hasMore;
        entries.assignAll(result.items);
      }
    });
  }

  void _onScroll() {
    if (!isOwner || !scroll.hasClients) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 300) {
      loadMore();
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || loadingMore.value || status.value != ViewStatus.success) {
      return;
    }
    loadingMore.value = true;
    try {
      final result = await _dealers.ledger(dealerId, page: _page + 1);
      _page += 1;
      _hasMore = result.hasMore;
      entries.addAll(result.items);
    } catch (error) {
      AppToast.error(messageOf(error));
    } finally {
      loadingMore.value = false;
    }
  }

  Future<void> recordPayment() async {
    await Get.toNamed<void>(
      AppRoutes.recordPaymentFor(dealerId),
      arguments: dealer.value,
    );
    await reload();
  }

  Future<void> newBill() async {
    await Get.toNamed<void>(AppRoutes.newBill, arguments: dealer.value);
    await reload();
  }

  Future<void> setOpeningBalance({required double amount, String? note}) async {
    final updated = await perform<Dealer>(
      () => _dealers.setOpeningBalance(dealerId, amount: amount, note: note),
      successMessage: 'Opening balance saved',
    );
    if (updated != null) await reload();
  }

  Future<void> addAdjustment({
    required double amount,
    required String note,
  }) async {
    final updated = await perform<Dealer>(
      () => _dealers.addAdjustment(dealerId, amount: amount, note: note),
      successMessage: 'Balance adjusted',
    );
    if (updated != null) await reload();
  }

  @override
  void onClose() {
    scroll.dispose();
    super.onClose();
  }
}
