import 'package:get/get.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/billing/controllers/billing_controller.dart';
import 'package:shivam_electricals/features/billing/data/bill_repository.dart';

class BillingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BillingController>(
      () => BillingController(
        Get.find<BillRepository>(),
        Get.find<SessionService>(),
      ),
    );
  }
}
