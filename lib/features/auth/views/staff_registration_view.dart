import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/config/env.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/auth/controllers/staff_registration_controller.dart';

class StaffRegistrationView extends GetView<StaffRegistrationController> {
  const StaffRegistrationView({super.key});

  static const Color _background = Color(0xFF050B18);
  static const Color _blue = Color(0xFF168DFF);
  static const Color _cyan = Color(0xFF62DFFF);
  static const Color _muted = Color(0xFF8CA5C3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Staff registration'),
      ),
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: AppGlassCard(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          Env.appName.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Request staff access',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'An administrator must approve your account and assign a store before you can sign in.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _muted),
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: controller.nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          decoration: _decoration(
                            label: 'Name',
                            icon: Icons.person_outline_rounded,
                          ),
                          validator: controller.validateName,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: controller.identifierController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          decoration: _decoration(
                            label: 'Email or phone',
                            icon: Icons.alternate_email_rounded,
                          ),
                          validator: controller.validateIdentifier,
                        ),
                        const SizedBox(height: 16),
                        Obx(
                          () => TextFormField(
                            controller: controller.passwordController,
                            obscureText: controller.obscurePassword.value,
                            textInputAction: TextInputAction.next,
                            style: const TextStyle(color: Colors.white),
                            decoration: _decoration(
                              label: 'Password (minimum 8 characters)',
                              icon: Icons.lock_outline_rounded,
                              suffix: IconButton(
                                onPressed: controller.obscurePassword.toggle,
                                icon: Icon(
                                  controller.obscurePassword.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: _muted,
                                ),
                              ),
                            ),
                            validator: controller.validatePassword,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Obx(
                          () => TextFormField(
                            controller: controller.confirmationController,
                            obscureText: controller.obscureConfirmation.value,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => controller.submit(),
                            style: const TextStyle(color: Colors.white),
                            decoration: _decoration(
                              label: 'Confirm password',
                              icon: Icons.lock_outline_rounded,
                              suffix: IconButton(
                                onPressed:
                                    controller.obscureConfirmation.toggle,
                                icon: Icon(
                                  controller.obscureConfirmation.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: _muted,
                                ),
                              ),
                            ),
                            validator: controller.validateConfirmation,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Obx(
                          () => SizedBox(
                            height: 52,
                            child: FilledButton(
                              onPressed: controller.busy.value
                                  ? null
                                  : controller.submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: _blue,
                                foregroundColor: Colors.white,
                              ),
                              child: controller.busy.value
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Submit request'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Get.offAllNamed(AppRoutes.login),
                          style: TextButton.styleFrom(foregroundColor: _cyan),
                          child: const Text('Already have an account? Sign in'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _muted),
      prefixIcon: Icon(icon, color: _cyan),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFF07172A),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF294561)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _cyan, width: 1.5),
      ),
      errorStyle: const TextStyle(color: Color(0xFFFF8B8B)),
    );
  }
}
