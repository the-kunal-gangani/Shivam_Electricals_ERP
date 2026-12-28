import 'package:get/get.dart';
import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/features/staff/controllers/staff_approval_controller.dart';
import 'package:shivam_electricals/features/staff/data/staff_management_repository.dart';

class StaffApprovalBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StaffManagementRepository>(
      () => StaffManagementRepository(Get.find<ApiClient>()),
    );
    Get.lazyPut<StaffApprovalController>(
      () => StaffApprovalController(Get.find<StaffManagementRepository>()),
    );
  }
}
