import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/features/reports/controllers/outstanding_controller.dart';

class OutstandingView extends GetView<OutstandingController> {
  const OutstandingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('To collect')),
      body: StateView(
        controller: controller,
        onRetry: controller.reload,
        emptyMessage: 'Nobody owes anything right now.',
        builder: () => RefreshIndicator(
          onRefresh: controller.reload,
          child: ListView.separated(
            controller: controller.scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: controller.items.length + 1,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index == controller.items.length) {
                return Obx(
                  () => controller.loadingMore.value
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox(height: 24),
                );
              }
              final dealer = controller.items[index];
              return ListTile(
                onTap: () => controller.open(dealer),
                title: Text(dealer.name),
                subtitle: Text(
                  [
                    dealer.dealerTypeLabel,
                    if (dealer.phone != null) dealer.phone!,
                  ].join('  ·  '),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatRupees(dealer.balance),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: dealer.overLimit ? AppColors.error : null,
                      ),
                    ),
                    if (dealer.overLimit)
                      Text(
                        'Over limit',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
