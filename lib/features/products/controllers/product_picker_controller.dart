import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/products/data/models/product.dart';
import 'package:shivam_electricals/features/products/data/models/product_pick.dart';
import 'package:shivam_electricals/features/products/data/product_repository.dart';

class ProductPickerController extends BaseController {
  ProductPickerController(this._products, this._session);

  final ProductRepository _products;
  final SessionService _session;

  final RxString query = ''.obs;
  final RxList<Product> items = <Product>[].obs;
  final RxBool loadingMore = false.obs;
  final ScrollController scroll = ScrollController();

  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;

  bool get canPickUnpriced => _session.isAdmin;

  bool isSelectable(ProductVariant variant) =>
      variant.isActive && (variant.rateSet || canPickUnpriced);

  @override
  void onInit() {
    super.onInit();
    debounce<String>(
      query,
      (_) => reload(),
      time: const Duration(milliseconds: 400),
    );
    scroll.addListener(_onScroll);
    reload();
  }

  Future<void> reload() {
    final id = ++_requestId;
    return load(() async {
      final result = await _products.search(query: query.value, page: 1);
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
      final result = await _products.search(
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

  void select(Product product, ProductVariant variant) {
    Get.back<ProductPick>(result: ProductPick(product, variant));
  }

  @override
  void onClose() {
    scroll.dispose();
    super.onClose();
  }
}
