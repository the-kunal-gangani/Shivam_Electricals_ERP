import 'package:get/get.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/payments/controllers/payment_detail_controller.dart';
import 'package:shivam_electricals/features/payments/data/payment_repository.dart';

class PaymentDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PaymentDetailController>(
      () => PaymentDetailController(
        Get.find<PaymentRepository>(),
        Get.find<SessionService>(),
      ),
    );
  }
}
