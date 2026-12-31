import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/payments/controllers/record_payment_controller.dart';

class RecordPaymentView extends GetView<RecordPaymentController> {
  const RecordPaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Record payment')),
      body: AppBackground(
        child: StateView(
          controller: controller,
          onRetry: controller.reloadDealer,
          builder: () => _Form(controller: controller),
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.controller});

  final RecordPaymentController controller;

  static const _modes = <(String, String)>[
    ('cash', 'Cash'),
    ('upi', 'UPI'),
    ('bank', 'Bank'),
    ('cheque', 'Cheque'),
    ('other', 'Other'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: controller.formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Obx(() {
            final dealer = controller.dealer.value;
            if (dealer == null) return const SizedBox.shrink();
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dealer.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      dealer.balance > 0
                          ? 'Owes ${formatRupees(dealer.balance)}'
                          : (dealer.balance < 0
                                ? 'Advance ${formatRupees(dealer.balance.abs())}'
                                : 'Nothing due'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: dealer.balance > 0
                            ? AppColors.error
                            : AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller.amount,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: controller.onAmountChanged,
                  validator: controller.validateAmount,
                  decoration: const InputDecoration(
                    labelText: 'Amount received',
                    prefixText: '₹ ',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TextButton(
                  onPressed: controller.fillFullAmount,
                  child: const Text('Full due'),
                ),
              ),
            ],
          ),
          if (controller.isOwner) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.discount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: controller.onDiscountChanged,
              validator: controller.validateDiscount,
              decoration: const InputDecoration(
                labelText: 'Discount (optional)',
                prefixText: '₹ ',
              ),
            ),
          ],
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 8,
              children: [
                for (final option in _modes)
                  ChoiceChip(
                    label: Text(option.$2),
                    selected: controller.mode.value == option.$1,
                    onSelected: (_) => controller.mode.value = option.$1,
                  ),
              ],
            ),
          ),
          Obx(
            () => controller.needsReference
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextFormField(
                      controller: controller.reference,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        labelText: 'Reference (UTR / cheque no.)',
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller.note,
            maxLength: 200,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          if (controller.isOwner)
            Obx(() {
              final date = controller.receivedOn.value;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text(
                  date == null
                      ? 'Received today'
                      : 'Received on ${date.day}/${date.month}/${date.year}',
                ),
                trailing: TextButton(
                  onPressed: () => controller.pickDate(context),
                  child: const Text('Change'),
                ),
              );
            }),
          const SizedBox(height: 8),
          Obx(() {
            final after = controller.balanceAfter;
            final text = after > 0
                ? 'Balance after: ${formatRupees(after)} due'
                : (after < 0
                      ? 'Balance after: ${formatRupees(after.abs())} advance'
                      : 'Balance after: cleared');
            return Text(text, style: theme.textTheme.titleMedium);
          }),
          const SizedBox(height: 20),
          Obx(
            () => FilledButton(
              onPressed: controller.busy.value ? null : controller.submit,
              child: controller.busy.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save payment'),
            ),
          ),
        ],
      ),
    );
  }
}
