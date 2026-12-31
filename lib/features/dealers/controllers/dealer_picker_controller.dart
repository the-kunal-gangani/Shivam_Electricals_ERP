import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/dealers/data/dealer_repository.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';

class DealerPickerController extends BaseController {
  DealerPickerController(this._dealers);

  final DealerRepository _dealers;

  final RxString query = ''.obs;
  final RxList<Dealer> items = <Dealer>[].obs;
  final RxBool loadingMore = false.obs;
  final Rxn<DealerTypes> typeInfo = Rxn<DealerTypes>();
  final ScrollController scroll = ScrollController();

  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;

  @override
  void onInit() {
    super.onInit();
    debounce<String>(
      query,
      (_) => reload(),
      time: const Duration(milliseconds: 400),
    );
    scroll.addListener(_onScroll);
    _loadTypes();
    reload();
  }

  Future<void> _loadTypes() async {
    try {
      typeInfo.value = await _dealers.types();
    } catch (_) {
      typeInfo.value = null;
    }
  }

  Future<void> reload() {
    final id = ++_requestId;
    return load(() async {
      final result = await _dealers.search(query: query.value, page: 1);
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
      final result = await _dealers.search(query: query.value, page: _page + 1);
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

  Future<Dealer?> createDealer({
    required String name,
    required String dealerType,
    String? phone,
  }) {
    return perform<Dealer>(
      () => _dealers.create(name: name, dealerType: dealerType, phone: phone),
      successMessage: 'Dealer added',
    );
  }

  void select(Dealer dealer) {
    Get.back<Dealer>(result: dealer);
  }

  void open(Dealer dealer) {
    Get.toNamed<void>(AppRoutes.dealerDetailFor(dealer.id));
  }

  @override
  void onClose() {
    scroll.dispose();
    super.onClose();
  }
}
