import 'package:get/get.dart';
import 'package:shivam_electricals/features/billing/controllers/bill_list_controller.dart';
import 'package:shivam_electricals/features/billing/data/bill_repository.dart';

class BillListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BillListController>(
      () => BillListController(Get.find<BillRepository>()),
    );
  }
}
