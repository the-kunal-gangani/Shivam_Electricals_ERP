import 'package:get/get.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/billing/controllers/bill_detail_controller.dart';
import 'package:shivam_electricals/features/billing/data/bill_repository.dart';

class BillDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BillDetailController>(
      () => BillDetailController(
        Get.find<BillRepository>(),
        Get.find<SessionService>(),
      ),
    );
  }
}
