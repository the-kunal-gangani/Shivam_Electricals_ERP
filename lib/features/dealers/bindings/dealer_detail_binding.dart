import 'package:get/get.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/dealers/controllers/dealer_detail_controller.dart';
import 'package:shivam_electricals/features/dealers/data/dealer_repository.dart';

class DealerDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DealerDetailController>(
      () => DealerDetailController(
        Get.find<DealerRepository>(),
        Get.find<SessionService>(),
      ),
    );
  }
}
