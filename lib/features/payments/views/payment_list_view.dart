import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/date_format.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/payments/controllers/payment_list_controller.dart';
import 'package:shivam_electricals/features/payments/data/models/payment.dart';

class PaymentListView extends GetView<PaymentListController> {
  const PaymentListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.recordNew,
        icon: const Icon(Icons.add),
        label: const Text('Record payment'),
      ),
      body: AppBackground(
        child: Column(
          children: [
            const _StatusChips(),
            Expanded(
              child: StateView(
                controller: controller,
                onRetry: controller.reload,
                emptyMessage: 'No payments yet.',
                builder: () => RefreshIndicator(
                  onRefresh: controller.reload,
                  child: ListView.separated(
                    controller: controller.scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: controller.items.length + 1,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index == controller.items.length) {
                        return Obx(
                          () => controller.loadingMore.value
                              ? const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        );
                      }
                      return _PaymentTile(
                        payment: controller.items[index],
                        onTap: controller.open,
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChips extends GetView<PaymentListController> {
  const _StatusChips();

  @override
  Widget build(BuildContext context) {
    const options = <(String?, String)>[
      (null, 'All'),
      ('active', 'Active'),
      ('void', 'Void'),
    ];
    return SizedBox(
      height: 52,
      child: Obx(
        () => ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          children: [
            for (final option in options)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(option.$2),
                  selected: controller.statusFilter.value == option.$1,
                  onSelected: (_) => controller.setStatus(option.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment, required this.onTap});

  final Payment payment;
  final void Function(Payment payment) onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () => onTap(payment),
      title: Row(
        children: [
          Flexible(
            child: Text(payment.dealerName, overflow: TextOverflow.ellipsis),
          ),
          if (payment.isVoid) ...[
            const SizedBox(width: 8),
            Text(
              'VOID',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        '${payment.receiptNo}  ·  ${payment.modeLabel}  ·  ${formatDateTime(payment.receivedAt)}',
      ),
      trailing: Text(
        formatRupees(payment.amount),
        style: theme.textTheme.titleSmall?.copyWith(
          decoration: payment.isVoid ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}
