import 'package:get/get.dart';
import 'package:shivam_electricals/features/payments/controllers/payment_list_controller.dart';
import 'package:shivam_electricals/features/payments/data/payment_repository.dart';

class PaymentListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PaymentListController>(
      () => PaymentListController(Get.find<PaymentRepository>()),
    );
  }
}
