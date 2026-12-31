import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/features/reports/controllers/low_stock_controller.dart';

class LowStockView extends GetView<LowStockController> {
  const LowStockView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Low stock')),
      body: StateView(
        controller: controller,
        onRetry: controller.reload,
        emptyMessage: 'Nothing is running low.',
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
              final item = controller.items[index];
              final label = item.label == 'Standard'
                  ? ''
                  : '  ·  ${item.label}';
              return ListTile(
                title: Text(item.name),
                subtitle: Text(
                  '${item.brand}${item.code == null ? '' : '  ·  ${item.code}'}$label',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.stockQty} left',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: item.stockQty <= 0
                            ? AppColors.error
                            : Colors.orange.shade800,
                      ),
                    ),
                    Text(
                      'reorder at ${item.reorderLevel}',
                      style: theme.textTheme.bodySmall,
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
