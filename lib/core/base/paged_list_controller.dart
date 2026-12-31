import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/network/paginated.dart';

abstract class PagedListController<T> extends BaseController {
  final RxList<T> items = <T>[].obs;
  final RxBool loadingMore = false.obs;
  final ScrollController scroll = ScrollController();

  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;

  Future<Paginated<T>> fetch(int page);

  @override
  void onInit() {
    super.onInit();
    scroll.addListener(_onScroll);
    reload();
  }

  Future<void> reload() {
    final id = ++_requestId;
    return load(() async {
      final result = await fetch(1);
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
      final result = await fetch(_page + 1);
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

  @override
  void onClose() {
    scroll.dispose();
    super.onClose();
  }
}
