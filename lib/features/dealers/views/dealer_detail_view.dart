import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/date_format.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/amount_note_dialog.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/dealers/controllers/dealer_detail_controller.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';
import 'package:shivam_electricals/features/dealers/data/models/ledger_entry.dart';

class DealerDetailView extends GetView<DealerDetailController> {
  const DealerDetailView({super.key});

  Future<void> _openingBalance(BuildContext context) async {
    final result = await showAmountNoteDialog(
      context: context,
      title: 'Opening balance',
      amountLabel: 'Amount the dealer owes (₹)',
    );
    if (result != null) {
      await controller.setOpeningBalance(
        amount: result.amount,
        note: result.note,
      );
    }
  }

  Future<void> _adjust(BuildContext context) async {
    final result = await showAmountNoteDialog(
      context: context,
      title: 'Adjust balance',
      amountLabel: 'Amount (₹, minus to reduce)',
      allowNegative: true,
      noteRequired: true,
    );
    if (result != null) {
      await controller.addAdjustment(amount: result.amount, note: result.note);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(controller.dealer.value?.name ?? 'Dealer')),
        actions: [
          if (controller.isOwner)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'opening') _openingBalance(context);
                if (value == 'adjust') _adjust(context);
              },
              itemBuilder: (_) => const [
                PopupMenuItem<String>(
                  value: 'opening',
                  child: Text('Set opening balance'),
                ),
                PopupMenuItem<String>(
                  value: 'adjust',
                  child: Text('Adjust balance'),
                ),
              ],
            ),
        ],
      ),
      body: AppBackground(
        child: StateView(
          controller: controller,
          onRetry: controller.reload,
          builder: () {
            final dealer = controller.dealer.value;
            if (dealer == null) return const SizedBox.shrink();
            return ListView.builder(
              controller: controller.scroll,
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: controller.isOwner ? controller.entries.length + 3 : 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _Header(dealer: dealer, controller: controller);
                }
                if (!controller.isOwner) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'The full statement is available to the owner.',
                    ),
                  );
                }
                if (index == 1) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      'Statement',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  );
                }
                final position = index - 2;
                if (position == controller.entries.length) {
                  return Obx(
                    () => controller.loadingMore.value
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : (controller.entries.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('No entries yet.'),
                                )
                              : const SizedBox.shrink()),
                  );
                }
                return _LedgerRow(entry: controller.entries[position]);
              },
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.dealer, required this.controller});

  final Dealer dealer;
  final DealerDetailController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final owes = dealer.balance > 0;
    final balanceText = owes
        ? formatRupees(dealer.balance)
        : (dealer.balance < 0
              ? '${formatRupees(dealer.balance.abs())} advance'
              : '₹0');

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dealer.dealerTypeLabel, style: theme.textTheme.bodySmall),
            if (dealer.phone != null) Text(dealer.phone!),
            const SizedBox(height: 12),
            Text('Outstanding', style: theme.textTheme.bodySmall),
            Text(
              balanceText,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: dealer.overLimit
                    ? AppColors.error
                    : (owes
                          ? Theme.of(context).colorScheme.onSurface
                          : AppColors.success),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dealer.overLimit
                  ? 'Over the credit limit of ${formatRupees(dealer.creditLimit)}'
                  : 'Credit limit ${formatRupees(dealer.creditLimit)}  ·  ${formatRupees(dealer.availableCredit)} available',
              style: theme.textTheme.bodySmall?.copyWith(
                color: dealer.overLimit
                    ? AppColors.error
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (controller.canPay)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: controller.recordPayment,
                      icon: const Icon(Icons.payments_outlined),
                      label: const Text('Payment'),
                    ),
                  ),
                if (controller.canPay && controller.canBill)
                  const SizedBox(width: 12),
                if (controller.canBill)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: controller.newBill,
                      icon: const Icon(Icons.receipt_long),
                      label: const Text('New bill'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({required this.entry});

  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final increases = entry.amount > 0;
    final amountText =
        '${increases ? '+' : '-'}${formatRupees(entry.amount.abs())}';

    return ListTile(
      dense: true,
      title: Text(entry.label),
      subtitle: Text(
        [
          formatDateTime(entry.createdAt),
          if (entry.note != null) entry.note!,
        ].join('  ·  '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            amountText,
            style: theme.textTheme.titleSmall?.copyWith(
              color: increases ? AppColors.error : AppColors.success,
            ),
          ),
          Text(
            'Bal ${formatRupees(entry.balanceAfter)}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
