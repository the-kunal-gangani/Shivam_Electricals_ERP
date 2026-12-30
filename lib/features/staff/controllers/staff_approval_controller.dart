import 'package:get/get.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/staff/data/staff_management_repository.dart';
import 'package:shivam_electricals/features/staff/models/staff_request.dart';
import 'package:shivam_electricals/features/staff/models/store_option.dart';

class StaffApprovalController extends BaseController {
  StaffApprovalController(this._repository);

  final StaffManagementRepository _repository;

  final pendingRequests = <StaffRequest>[].obs;
  final stores = <StoreOption>[].obs;
  final selectedStoreIds = <String, String>{}.obs;

  @override
  void onReady() {
    super.onReady();
    loadRequests();
  }

  Future<void> loadRequests() async {
    await load(() async {
      final availableStores = await _repository.getStores();
      final requests = await _repository.getPendingRequests();
      stores.assignAll(availableStores);
      pendingRequests.assignAll(requests);
      selectedStoreIds.clear();
    }, isEmpty: () => pendingRequests.isEmpty);
  }

  void selectStore(String staffId, String? storeId) {
    if (storeId == null) {
      selectedStoreIds.remove(staffId);
    } else {
      selectedStoreIds[staffId] = storeId;
    }
  }

  Future<void> approve(StaffRequest request) async {
    final storeId = selectedStoreIds[request.id];
    if (storeId == null) {
      AppToast.error('Select a store before approving this request.');
      return;
    }

    final approved = await perform<bool>(() async {
      await _repository.approveRequest(staffId: request.id, storeId: storeId);
      return true;
    }, successMessage: 'Staff account approved.');

    if (approved == true) await loadRequests();
  }

  Future<void> reject(StaffRequest request) async {
    final rejected = await perform<bool>(() async {
      await _repository.reject(request.id);
      return true;
    }, successMessage: 'Request rejected');

    if (rejected == true) {
      pendingRequests.removeWhere((item) => item.id == request.id);
      selectedStoreIds.remove(request.id);
      if (pendingRequests.isEmpty) status.value = ViewStatus.empty;
    }
  }
}
