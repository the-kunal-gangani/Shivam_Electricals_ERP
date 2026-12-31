import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/config/env.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/dashboard/controllers/dashboard_controller.dart';

class AdminHomeView extends GetView<DashboardController> {
  const AdminHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppGlassCard(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.bolt_rounded, size: 28),
                          const SizedBox(height: 12),
                          Text(
                            Env.appName.toUpperCase(),
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: const Color(0xFF8CA5C3),
                                  letterSpacing: 2,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Welcome, ${controller.user?.name ?? 'Admin'}',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    DashboardAction(
                      icon: Icons.receipt_long,
                      title: 'New bill',
                      subtitle: 'Create and finalize an invoice',
                      onTap: () => Get.toNamed<void>(AppRoutes.newBill),
                    ),
                    DashboardAction(
                      icon: Icons.list_alt,
                      title: 'Bills',
                      subtitle: 'View, search and manage bills',
                      onTap: () => Get.toNamed<void>(AppRoutes.bills),
                    ),
                    DashboardAction(
                      icon: Icons.storefront_outlined,
                      title: 'Dealers',
                      subtitle: 'Manage accounts and balances',
                      onTap: () => Get.toNamed<void>(AppRoutes.dealers),
                    ),
                    DashboardAction(
                      icon: Icons.payments_outlined,
                      title: 'Payments',
                      subtitle: 'Record and review receipts',
                      onTap: () => Get.toNamed<void>(AppRoutes.payments),
                    ),
                    DashboardAction(
                      icon: Icons.group_add_outlined,
                      title: 'Staff requests',
                      subtitle: 'Approve and assign staff access',
                      onTap: () => Get.toNamed<void>(AppRoutes.staffApprovals),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
