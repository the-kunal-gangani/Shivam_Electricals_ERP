import 'package:get/get.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/dealers/data/dealer_repository.dart';
import 'package:shivam_electricals/features/payments/controllers/record_payment_controller.dart';
import 'package:shivam_electricals/features/payments/data/payment_repository.dart';

class RecordPaymentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RecordPaymentController>(
      () => RecordPaymentController(
        Get.find<PaymentRepository>(),
        Get.find<DealerRepository>(),
        Get.find<SessionService>(),
      ),
    );
  }
}
