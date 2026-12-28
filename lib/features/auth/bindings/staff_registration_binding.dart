import 'package:get/get.dart';
import 'package:shivam_electricals/features/auth/controllers/staff_registration_controller.dart';
import 'package:shivam_electricals/features/auth/data/auth_repository.dart';

class StaffRegistrationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StaffRegistrationController>(
      () => StaffRegistrationController(Get.find<AuthRepository>()),
    );
  }
}
