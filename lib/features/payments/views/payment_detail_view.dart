import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/date_format.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/reason_dialog.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/payments/controllers/payment_detail_controller.dart';
import 'package:shivam_electricals/features/payments/data/models/payment.dart';

class PaymentDetailView extends GetView<PaymentDetailController> {
  const PaymentDetailView({super.key});

  Future<void> _void(BuildContext context) async {
    final reason = await showReasonDialog(
      context: context,
      title: 'Void this payment?',
      label: 'Reason for voiding',
      confirm: 'Void payment',
    );
    if (reason != null) await controller.voidPayment(reason);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(controller.payment.value?.receiptNo ?? 'Receipt'),
        ),
        actions: [
          Obx(
            () => controller.payment.value == null
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      IconButton(
                        onPressed: controller.sharePdf,
                        icon: const Icon(Icons.share),
                        tooltip: 'Share receipt',
                      ),
                      IconButton(
                        onPressed: controller.printPdf,
                        icon: const Icon(Icons.print),
                        tooltip: 'Print',
                      ),
                    ],
                  ),
          ),
        ],
      ),
      body: AppBackground(
        child: StateView(
          controller: controller,
          onRetry: controller.reload,
          builder: () {
            final payment = controller.payment.value;
            if (payment == null) return const SizedBox.shrink();
            return _Content(payment: payment, controller: controller);
          },
        ),
      ),
      bottomNavigationBar: Obx(
        () => controller.canVoid
            ? Material(
                elevation: 8,
                color: Theme.of(context).colorScheme.surface,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      onPressed: controller.busy.value
                          ? null
                          : () => _void(context),
                      child: const Text('Void payment'),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.payment, required this.controller});

  final Payment payment;
  final PaymentDetailController controller;

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool bold = false,
  }) {
    final style = bold
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Text(value, style: style)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balance = payment.balanceAfter;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (controller.overpaid)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade800.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'More than the due amount was received. The extra is kept as an advance.',
              style: TextStyle(color: Colors.orange.shade800),
            ),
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
                        payment.dealerName,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (payment.isVoid)
                      Text(
                        'VOID',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _row(
                  context,
                  'Amount received',
                  formatRupees(payment.amount),
                  bold: true,
                ),
                if (payment.discount > 0)
                  _row(context, 'Discount', formatRupees(payment.discount)),
                if (payment.discount > 0)
                  _row(
                    context,
                    'Total credited',
                    formatRupees(payment.totalCredited),
                  ),
                _row(context, 'Mode', payment.modeLabel),
                if (payment.reference != null)
                  _row(context, 'Reference', payment.reference!),
                if (payment.note != null) _row(context, 'Note', payment.note!),
                _row(
                  context,
                  'Received on',
                  formatDateTime(payment.receivedAt),
                ),
                const Divider(),
                _row(
                  context,
                  'Balance after',
                  balance < 0
                      ? '${formatRupees(balance.abs())} advance'
                      : formatRupees(balance),
                  bold: true,
                ),
                if (payment.isVoid && payment.voidReason != null)
                  _row(context, 'Voided because', payment.voidReason!),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
