import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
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
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Welcome, ${controller.user?.name ?? ''}'),
            const SizedBox(height: 16),
            SizedBox(
              width: 220,
              child: FilledButton.icon(
                onPressed: () => Get.toNamed<void>(AppRoutes.newBill),
                icon: const Icon(Icons.receipt_long),
                label: const Text('New bill'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 220,
              child: OutlinedButton.icon(
                onPressed: () => Get.toNamed<void>(AppRoutes.bills),
                icon: const Icon(Icons.list_alt),
                label: const Text('Bills'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 220,
              child: OutlinedButton.icon(
                onPressed: () => Get.toNamed<void>(AppRoutes.staffApprovals),
                icon: const Icon(Icons.group_add_outlined),
                label: const Text('Staff requests'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
