import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/features/dashboard/controllers/staff_dashboard_controller.dart';
import 'package:shivam_electricals/features/dashboard/widgets/kpi_card.dart';

class StaffHomeView extends GetView<StaffDashboardController> {
  const StaffHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            onPressed: controller.reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
          ),
        ],
      ),
      floatingActionButton: controller.canBill
          ? FloatingActionButton.extended(
              onPressed: () => Get.toNamed<void>(AppRoutes.newBill),
              icon: const Icon(Icons.receipt_long),
              label: const Text('New bill'),
            )
          : null,
      body: StateView(
        controller: controller,
        onRetry: controller.reload,
        builder: () {
          final summary = controller.summary.value;
          if (summary == null) return const SizedBox.shrink();
          return RefreshIndicator(
            onRefresh: controller.reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              children: [
                Text(
                  'Hello, ${controller.userName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                KpiRow(
                  left: KpiCard(
                    title: 'My sales today',
                    value: formatRupees(summary.todayTotal),
                    subtitle: '${summary.todayBills} bill(s)',
                  ),
                  right: KpiCard(
                    title: 'My sales this month',
                    value: formatRupees(summary.monthTotal),
                    subtitle: '${summary.monthBills} bill(s)',
                  ),
                ),
                KpiRow(
                  left: KpiCard(
                    title: 'Drafts waiting',
                    value: '${summary.draftsPending}',
                    subtitle: 'for the owner to price',
                    onTap: () =>
                        Get.toNamed<void>(AppRoutes.bills, arguments: 'draft'),
                  ),
                  right: KpiCard(
                    title: 'Low stock items',
                    value: '${summary.lowStockItems}',
                    subtitle: controller.canSeeStock ? 'tap to see' : null,
                    onTap: controller.canSeeStock
                        ? () => Get.toNamed<void>(AppRoutes.lowStock)
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: () => Get.toNamed<void>(AppRoutes.bills),
                      icon: const Icon(Icons.list_alt),
                      label: const Text('My bills'),
                    ),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: () => Get.toNamed<void>(AppRoutes.dealers),
                      icon: const Icon(Icons.storefront_outlined),
                      label: const Text('Dealers'),
                    ),
                    if (controller.canPay)
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        onPressed: () => Get.toNamed<void>(AppRoutes.payments),
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text('Payments'),
                      ),
                  ],
                ),
                const SizedBox(height: 90),
              ],
            ),
          );
        },
      ),
    );
  }
}
