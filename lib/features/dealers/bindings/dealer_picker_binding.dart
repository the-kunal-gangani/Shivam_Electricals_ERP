import 'package:get/get.dart';
import 'package:shivam_electricals/features/dealers/controllers/dealer_picker_controller.dart';
import 'package:shivam_electricals/features/dealers/data/dealer_repository.dart';

class DealerPickerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DealerPickerController>(
      () => DealerPickerController(Get.find<DealerRepository>()),
    );
  }
}
