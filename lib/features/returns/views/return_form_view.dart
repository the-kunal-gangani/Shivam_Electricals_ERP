import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/number_input_dialog.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/features/returns/controllers/return_form_controller.dart';

class ReturnFormView extends GetView<ReturnFormController> {
  const ReturnFormView({super.key});

  static const _outcomes = <(String, String)>[
    ('credit', 'Credit'),
    ('refund', 'Refund'),
    ('replacement', 'Replacement'),
  ];

  static const _hints = <String, String>{
    'credit': 'The value is taken off what the dealer owes.',
    'refund': 'You hand the money back. The dealer\'s balance does not change.',
    'replacement': 'The same items go out again. No money moves.',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text('Return  ·  ${controller.bill?.number ?? ''}')),
      ),
      body: StateView(
        controller: controller,
        onRetry: () async {},
        builder: () {
          final bill = controller.bill;
          if (bill == null) return const SizedBox.shrink();
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text(bill.dealer.name, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Obx(
                () => SegmentedButton<String>(
                  segments: [
                    for (final option in _outcomes)
                      ButtonSegment<String>(
                        value: option.$1,
                        label: Text(option.$2),
                      ),
                  ],
                  selected: {controller.outcome.value},
                  onSelectionChanged: (selection) =>
                      controller.outcome.value = selection.first,
                ),
              ),
              const SizedBox(height: 6),
              Obx(
                () => Text(
                  _hints[controller.outcome.value] ?? '',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'How many are coming back?',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              for (var index = 0; index < bill.items.length; index++)
                _LineCard(index: index, controller: controller),
              const SizedBox(height: 8),
              Obx(
                () => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Put the returned items back in stock'),
                  subtitle: const Text('Turn off for damaged goods'),
                  value: controller.restock.value,
                  onChanged: (value) => controller.restock.value = value,
                ),
              ),
              TextField(
                controller: controller.reason,
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Reason'),
              ),
              const SizedBox(height: 90),
            ],
          );
        },
      ),
      bottomNavigationBar: Material(
        elevation: 8,
        color: theme.colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Obx(
              () => Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.outcome.value == 'replacement'
                          ? 'No money moves'
                          : formatRupees(controller.total),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: FilledButton(
                      onPressed: controller.busy.value
                          ? null
                          : controller.submit,
                      child: controller.busy.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save return'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.index, required this.controller});

  final int index;
  final ReturnFormController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = controller.bill!.items[index];
    final label = item.variantLabel == null || item.variantLabel == 'Standard'
        ? ''
        : '  ·  ${item.variantLabel}';

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Obx(() {
          final qty = controller.qtys[index];
          final rate = controller.rates[index];
          final error = controller.fieldErrors['items.$index'];
          final showRate = controller.outcome.value != 'replacement';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: theme.textTheme.titleSmall),
              Text(
                'Billed ${item.qty}$label  ·  at ${formatRupees(item.rate)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    error,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              Row(
                children: [
                  IconButton(
                    onPressed: qty > 0
                        ? () => controller.changeQty(index, -1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$qty', style: theme.textTheme.titleMedium),
                  IconButton(
                    onPressed: qty < item.qty
                        ? () => controller.changeQty(index, 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  const Spacer(),
                  if (showRate && qty > 0)
                    InkWell(
                      onTap: () async {
                        final value = await showNumberDialog(
                          context: context,
                          title: 'Rate per piece',
                          label: 'Rate (₹)',
                          initial: rate,
                        );
                        if (value != null) controller.setRate(index, value);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${formatRupees(rate)} each',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.primary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            Text(
                              formatRupees(rate * qty),
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
