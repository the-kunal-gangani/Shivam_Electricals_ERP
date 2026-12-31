import 'package:get/get.dart';
import 'package:shivam_electricals/features/returns/controllers/return_form_controller.dart';
import 'package:shivam_electricals/features/returns/data/return_repository.dart';

class ReturnFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReturnFormController>(
      () => ReturnFormController(Get.find<ReturnRepository>()),
    );
  }
}
