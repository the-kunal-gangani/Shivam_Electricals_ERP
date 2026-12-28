import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/features/auth/data/auth_repository.dart';

class StaffRegistrationController extends BaseController {
  StaffRegistrationController(this._auth);

  final AuthRepository _auth;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmationController = TextEditingController();
  final obscurePassword = true.obs;
  final obscureConfirmation = true.obs;

  String? validateName(String? value) {
    if (value == null || value.trim().length < 2) {
      return 'Enter your name';
    }
    return null;
  }

  String? validateIdentifier(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your email or phone';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  String? validateConfirmation(String? value) {
    if (value != passwordController.text) return 'Passwords do not match';
    return null;
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final submitted = await perform<bool>(
      () async {
        await _auth.registerStaff(
          name: nameController.text,
          identifier: identifierController.text,
          password: passwordController.text,
        );
        return true;
      },
      successMessage:
          'Request sent. An administrator must approve your account.',
    );

    if (submitted == true) Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    nameController.dispose();
    identifierController.dispose();
    passwordController.dispose();
    confirmationController.dispose();
    super.onClose();
  }
}
