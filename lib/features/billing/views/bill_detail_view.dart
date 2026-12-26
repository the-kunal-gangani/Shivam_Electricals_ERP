import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/date_format.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/features/billing/controllers/bill_detail_controller.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';

class BillDetailView extends GetView<BillDetailController> {
  const BillDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(controller.detail.value?.bill.number ?? 'Bill')),
      ),
      body: StateView(
        controller: controller,
        onRetry: controller.reload,
        builder: () {
          final detail = controller.detail.value;
          if (detail == null) return const SizedBox.shrink();
          return _Content(detail: detail, controller: controller);
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.detail, required this.controller});

  final BillDetail detail;
  final BillDetailController controller;

  Widget _banner(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(text, style: TextStyle(color: color)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bill = detail.bill;
    final statusColor = bill.isCancelled
        ? AppColors.error
        : (bill.isDraft ? Colors.orange.shade800 : AppColors.success);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (controller.convertedToDraft)
          _banner(
            'Saved as a draft. The owner will set the rates.',
            AppColors.primary,
          ),
        if (controller.overLimit)
          _banner(
            'This bill took the dealer over their credit limit.',
            Colors.orange.shade800,
          ),
        for (final warning in controller.warnings)
          _banner(
            '${warning.name} is now at ${warning.stockQty} in stock.',
            Colors.orange.shade800,
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        bill.dealer.name,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    Chip(
                      label: Text(bill.status.toUpperCase()),
                      labelStyle: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(color: statusColor),
                      backgroundColor: Colors.transparent,
                    ),
                  ],
                ),
                if (bill.dealer.phone != null) Text(bill.dealer.phone!),
                const SizedBox(height: 8),
                Text(
                  'Date: ${formatDateTime(bill.finalizedAt ?? bill.createdAt)}',
                  style: theme.textTheme.bodySmall,
                ),
                Text(
                  'Type: ${bill.billType}',
                  style: theme.textTheme.bodySmall,
                ),
                if (bill.isCancelled && bill.cancelReason != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Cancelled: ${bill.cancelReason}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (var index = 0; index < bill.items.length; index++)
                _ItemRow(serial: index + 1, item: bill.items[index]),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text('Total', style: theme.textTheme.titleMedium),
                    const Spacer(),
                    Text(
                      bill.total == null
                          ? 'Rates pending'
                          : formatRupees(bill.total),
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (bill.note != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Note: ${bill.note}',
              style: theme.textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.serial, required this.item});

  final int serial;
  final BillItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = [
      if (item.variantLabel != null && item.variantLabel != 'Standard')
        item.variantLabel!,
      '${item.qty} × ${item.rate == null ? '-' : formatRupees(item.rate)}',
    ].join('  ·  ');

    return ListTile(
      dense: true,
      leading: Text('$serial', style: theme.textTheme.bodySmall),
      title: Text(item.name),
      subtitle: Text(detail),
      trailing: Text(
        item.amount == null ? '-' : formatRupees(item.amount),
        style: theme.textTheme.titleSmall,
      ),
    );
  }
}
