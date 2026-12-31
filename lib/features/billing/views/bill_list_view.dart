import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/date_format.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/billing/controllers/bill_list_controller.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';

class BillListView extends GetView<BillListController> {
  const BillListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          onChanged: (value) => controller.query.value = value,
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          decoration: const InputDecoration(
            hintText: 'Search bill number or dealer',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.createNew,
        icon: const Icon(Icons.add),
        label: const Text('New bill'),
      ),
      body: AppBackground(
        child: Column(
          children: [
            const _StatusChips(),
            Expanded(
              child: StateView(
                controller: controller,
                onRetry: controller.reload,
                emptyMessage: 'No bills yet.',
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
                      return _BillTile(
                        bill: controller.items[index],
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

class _StatusChips extends GetView<BillListController> {
  const _StatusChips();

  @override
  Widget build(BuildContext context) {
    const options = <(String?, String)>[
      (null, 'All'),
      ('final', 'Final'),
      ('draft', 'Drafts'),
      ('cancelled', 'Cancelled'),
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

class _BillTile extends StatelessWidget {
  const _BillTile({required this.bill, required this.onTap});

  final BillSummary bill;
  final void Function(BillSummary bill) onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeColor = bill.status == 'cancelled'
        ? AppColors.error
        : (bill.status == 'draft' ? Colors.orange.shade800 : null);

    return ListTile(
      onTap: () => onTap(bill),
      title: Row(
        children: [
          Flexible(
            child: Text(bill.dealerName, overflow: TextOverflow.ellipsis),
          ),
          if (badgeColor != null) ...[
            const SizedBox(width: 8),
            Text(
              bill.status.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: badgeColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        '${bill.number}  ·  ${bill.itemCount} item(s)  ·  ${formatDateTime(bill.finalizedAt ?? bill.createdAt)}',
      ),
      trailing: Text(
        bill.total == null ? 'Rates pending' : formatRupees(bill.total),
        style: theme.textTheme.titleSmall?.copyWith(
          decoration: bill.status == 'cancelled'
              ? TextDecoration.lineThrough
              : null,
        ),
      ),
    );
  }
}
