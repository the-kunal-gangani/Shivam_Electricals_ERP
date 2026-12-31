import 'package:get/get.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/auth/data/auth_repository.dart';
import 'package:shivam_electricals/features/dashboard/controllers/owner_dashboard_controller.dart';
import 'package:shivam_electricals/features/dashboard/controllers/staff_dashboard_controller.dart';
import 'package:shivam_electricals/features/reports/data/report_repository.dart';

class OwnerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OwnerDashboardController>(
      () => OwnerDashboardController(
        Get.find<ReportRepository>(),
        Get.find<SessionService>(),
        Get.find<AuthRepository>(),
      ),
    );
  }
}

class StaffDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StaffDashboardController>(
      () => StaffDashboardController(
        Get.find<ReportRepository>(),
        Get.find<SessionService>(),
        Get.find<AuthRepository>(),
      ),
    );
  }
}
