import 'package:get/get.dart';
import 'package:shivam_electricals/features/reports/controllers/low_stock_controller.dart';
import 'package:shivam_electricals/features/reports/controllers/outstanding_controller.dart';
import 'package:shivam_electricals/features/reports/data/report_repository.dart';

class OutstandingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OutstandingController>(
      () => OutstandingController(Get.find<ReportRepository>()),
    );
  }
}

class LowStockBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LowStockController>(
      () => LowStockController(Get.find<ReportRepository>()),
    );
  }
}
