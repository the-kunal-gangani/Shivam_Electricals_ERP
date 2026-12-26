import 'package:get/get.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/products/controllers/product_picker_controller.dart';
import 'package:shivam_electricals/features/products/data/product_repository.dart';

class ProductPickerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductPickerController>(
      () => ProductPickerController(
        Get.find<ProductRepository>(),
        Get.find<SessionService>(),
      ),
    );
  }
}
