import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/number_input_dialog.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/billing/controllers/billing_controller.dart';
import 'package:shivam_electricals/features/billing/data/models/cart_line.dart';

class BillingView extends GetView<BillingController> {
  const BillingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New bill')),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            const _DealerCard(),
            const _Notices(),
            if (controller.isOwner) const _TypeSelector(),
            const _ItemsHeader(),
            Obx(
              () => Column(
                children: [
                  if (controller.lines.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Text('No items yet. Tap "Add item".'),
                    ),
                  for (final line in controller.lines.toList())
                    _LineCard(line: line),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller.note,
              maxLength: 200,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            const SizedBox(height: 90),
          ],
        ),
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

class _DealerCard extends GetView<BillingController> {
  const _DealerCard();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final dealer = controller.dealer.value;
      return Card(
        child: ListTile(
          onTap: controller.pickDealer,
          leading: const Icon(Icons.storefront_outlined),
          title: Text(dealer?.name ?? 'Choose dealer'),
          subtitle: dealer == null
              ? null
              : Text(
                  '${dealer.dealerTypeLabel}  ·  Due ${formatRupees(dealer.balance)} of ${formatRupees(dealer.creditLimit)} limit',
                ),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
    });
  }
}

class _Notices extends GetView<BillingController> {
  const _Notices();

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
    return Obx(
      () => Column(
        children: [
          if (controller.willBeDraft)
            _banner(
              'Rates for this dealer are set by the owner. This will be saved as a draft.',
              AppColors.primary,
            ),
          if (controller.blockedByLimit)
            _banner(
              'Credit limit crossed. Ask the owner to make this bill.',
              AppColors.error,
            )
          else if (controller.crossesLimit)
            _banner(
              'This bill crosses the dealer\'s credit limit.',
              Colors.orange.shade800,
            ),
        ],
      ),
    );
  }
}

class _TypeSelector extends GetView<BillingController> {
  const _TypeSelector();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Obx(
        () => SegmentedButton<String>(
          segments: const [
            ButtonSegment<String>(value: 'wholesale', label: Text('Wholesale')),
            ButtonSegment<String>(value: 'retail', label: Text('Retail')),
          ],
          selected: {controller.billType.value},
          onSelectionChanged: (selection) =>
              controller.billType.value = selection.first,
        ),
      ),
    );
  }
}

class _ItemsHeader extends GetView<BillingController> {
  const _ItemsHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Text('Items', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          TextButton.icon(
            onPressed: controller.addItem,
            icon: const Icon(Icons.add),
            label: const Text('Add item'),
          ),
        ],
      ),
    );
  }
}

class _LineCard extends GetView<BillingController> {
  const _LineCard({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variantId = line.variant.id;
    final overStock = line.qty > line.variant.stockQty;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    line.product.name,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  onPressed: () => controller.remove(variantId),
                  icon: const Icon(Icons.close),
                  tooltip: 'Remove',
                ),
              ],
            ),
            Text(
              line.variant.label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (overStock)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Only ${line.variant.stockQty} in stock',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.orange.shade800,
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                IconButton(
                  onPressed: () => controller.changeQty(variantId, -1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                InkWell(
                  onTap: () async {
                    final value = await showNumberDialog(
                      context: context,
                      title: 'Quantity',
                      label: 'Pieces',
                      initial: line.qty.toDouble(),
                      integer: true,
                      min: 1,
                    );
                    if (value != null) {
                      controller.setQty(variantId, value.round());
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      '${line.qty}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => controller.changeQty(variantId, 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
                const Spacer(),
                Obx(() => _RateAndAmount(line: line)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RateAndAmount extends GetView<BillingController> {
  const _RateAndAmount({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current =
        controller.lines.firstWhereOrNull(
          (entry) => entry.variant.id == line.variant.id,
        ) ??
        line;
    final rate = controller.rateOf(current);

    if (controller.ratesHidden) {
      return Text('Rate set by owner', style: theme.textTheme.bodySmall);
    }

    final rateText = rate == null ? 'Set rate' : '${formatRupees(rate)} each';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (controller.isOwner)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (current.customRate != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => controller.setRate(current.variant.id, null),
                  icon: const Icon(Icons.restart_alt, size: 18),
                  tooltip: 'Use default rate',
                ),
              InkWell(
                onTap: () async {
                  final value = await showNumberDialog(
                    context: context,
                    title: 'Rate per piece',
                    label: 'Rate (₹)',
                    initial: rate,
                  );
                  if (value != null) {
                    controller.setRate(current.variant.id, value);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    rateText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: rate == null ? AppColors.error : AppColors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          )
        else
          Text(rateText, style: theme.textTheme.bodyMedium),
        if (rate != null)
          Text(
            formatRupees(rate * current.qty),
            style: theme.textTheme.titleSmall,
          ),
      ],
    );
  }
}

class _BottomBar extends GetView<BillingController> {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 8,
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Obx(() {
            final draft = controller.willBeDraft;
            return Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${controller.lines.length} item(s)',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        draft
                            ? 'Rates by owner'
                            : formatRupees(controller.total),
                        style: theme.textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: FilledButton(
                    onPressed: controller.canSubmit ? controller.submit : null,
                    child: controller.busy.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(draft ? 'Save draft' : 'Create bill'),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
