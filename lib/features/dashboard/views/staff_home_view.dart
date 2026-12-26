import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/dashboard/controllers/dashboard_controller.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';
import 'package:shivam_electricals/features/products/data/models/product_pick.dart';

class StaffHomeView extends GetView<DashboardController> {
  const StaffHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Dashboard'),
        actions: [
          IconButton(
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Column(
          children: [
            Text('Welcome, ${controller.user?.name ?? ''}'),
            FilledButton(
              onPressed: () async {
                final pick = await Get.toNamed<ProductPick>(
                  AppRoutes.productPicker,
                );
                if (pick != null) {
                  AppToast.success(
                    '${pick.product.name} / ${pick.variant.label}',
                  );
                }
              },
              child: const Text('Test item picker'),
            ),
            FilledButton(
              onPressed: () async {
                final dealer = await Get.toNamed<Dealer>(
                  AppRoutes.dealerPicker,
                );
                if (dealer != null) AppToast.success(dealer.name);
              },
              child: const Text('Test dealer picker'),
            ),
          ],
        ),
      ),
    );
  }
}
