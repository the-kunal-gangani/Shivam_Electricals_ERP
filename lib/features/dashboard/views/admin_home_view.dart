import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/features/dashboard/controllers/owner_dashboard_controller.dart';
import 'package:shivam_electricals/features/dashboard/widgets/kpi_card.dart';
import 'package:shivam_electricals/features/dashboard/widgets/mini_bar_chart.dart';
import 'package:shivam_electricals/features/dashboard/widgets/split_bar.dart';
import 'package:shivam_electricals/features/reports/data/models/report_models.dart';

class AdminHomeView extends GetView<OwnerDashboardController> {
  const AdminHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: controller.reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: StateView(
        controller: controller,
        onRetry: controller.reload,
        builder: () {
          final summary = controller.summary.value;
          if (summary == null) return const SizedBox.shrink();
          return RefreshIndicator(
            onRefresh: controller.reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              children: [
                Text(
                  'Hello, ${controller.userName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const _RangeChips(),
                const SizedBox(height: 8),
                _Kpis(summary: summary, controller: controller),
                _SplitCard(summary: summary),
                _ProfitCard(profit: summary.profit),
                _StockCard(stock: summary.stock),
                _WeekChart(days: controller.lastWeek.toList()),
                _TopDealers(items: controller.topDealers.toList()),
                _StaffSales(items: controller.staffSales.toList()),
                const _Actions(),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RangeChips extends GetView<OwnerDashboardController> {
  const _RangeChips();

  @override
  Widget build(BuildContext context) {
    const options = <(DashboardRange, String)>[
      (DashboardRange.today, 'Today'),
      (DashboardRange.week, '7 days'),
      (DashboardRange.month, 'This month'),
    ];
    return Obx(
      () => Wrap(
        spacing: 8,
        children: [
          for (final option in options)
            ChoiceChip(
              label: Text(option.$2),
              selected: controller.range.value == option.$1,
              onSelected: (_) => controller.setRange(option.$1),
            ),
        ],
      ),
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.summary, required this.controller});

  final SummaryReport summary;
  final OwnerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    final sales = summary.sales;
    final returns = summary.returns;
    final collections = summary.collections;
    final outstanding = summary.outstanding;

    return Column(
      children: [
        KpiRow(
          left: KpiCard(
            title: 'Sales',
            value: formatRupees(sales.total),
            subtitle: '${sales.count} bill(s)',
            onTap: () => Get.toNamed<void>(AppRoutes.bills),
          ),
          right: KpiCard(
            title: 'Collected',
            value: formatRupees(collections.received),
            subtitle: collections.discountGiven > 0
                ? '${formatRupees(collections.discountGiven)} discount given'
                : '${collections.count} payment(s)',
            valueColor: AppColors.success,
            onTap: () => Get.toNamed<void>(AppRoutes.payments),
          ),
        ),
        KpiRow(
          left: KpiCard(
            title: 'Net sales',
            value: formatRupees(summary.netSales),
            subtitle: (returns.creditTotal + returns.refundTotal) > 0
                ? 'after ${formatRupees(returns.creditTotal + returns.refundTotal)} returns'
                : 'no returns',
          ),
          right: KpiCard(
            title: 'To collect',
            value: formatRupees(outstanding.receivable),
            subtitle: outstanding.overLimitDealers > 0
                ? '${outstanding.dealersOwing} dealers  ·  ${outstanding.overLimitDealers} over limit'
                : '${outstanding.dealersOwing} dealers owe',
            valueColor: outstanding.overLimitDealers > 0
                ? AppColors.error
                : null,
            onTap: () => Get.toNamed<void>(AppRoutes.outstanding),
          ),
        ),
      ],
    );
  }
}

class _SplitCard extends StatelessWidget {
  const _SplitCard({required this.summary});

  final SummaryReport summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wholesale = summary.sales.wholesale;
    final retail = summary.sales.retail;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wholesale vs retail', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            SplitBar(first: wholesale.total, second: retail.total),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Wholesale  ${formatRupees(wholesale.total)}  (${wholesale.count})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Text(
                  'Retail  ${formatRupees(retail.total)}  (${retail.count})',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.orange.shade700,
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

class _ProfitCard extends StatelessWidget {
  const _ProfitCard({required this.profit});

  final ProfitFigures profit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coverage = profit.coveragePercent;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profit', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            if (coverage == null)
              Text(
                'No buying rates were recorded for these sales, so profit cannot be worked out.',
                style: theme.textTheme.bodySmall,
              )
            else ...[
              Text(
                formatRupees(profit.profit),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: profit.profit < 0
                      ? AppColors.error
                      : AppColors.success,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Only on the ${coverage.toStringAsFixed(coverage == coverage.roundToDouble() ? 0 : 1)}% of sales that have a buying rate recorded.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard({required this.stock});

  final StockFigures stock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.toNamed<void>(AppRoutes.lowStock),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Stock', style: theme.textTheme.titleSmall),
                  const Spacer(),
                  if (stock.lowStockItems > 0)
                    Text(
                      '${stock.lowStockItems} low  ›',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.orange.shade800,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${stock.pieces} pieces on hand',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                '${stock.outOfStock} out of stock'
                '${stock.negative > 0 ? '  ·  ${stock.negative} below zero' : ''}'
                '  ·  ${formatRupees(stock.valueAtCost)} at cost (${stock.itemsValued} items valued)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days});

  final List<DailySale> days;

  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last 7 days', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            MiniBarChart(
              values: [for (final day in days) day.total],
              labels: [
                for (final day in days)
                  _names[DateTime.tryParse(day.date)?.weekday.clamp(1, 7) ==
                          null
                      ? 0
                      : DateTime.parse(day.date).weekday - 1],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopDealers extends StatelessWidget {
  const _TopDealers({required this.items});

  final List<TopDealer> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 2),
              child: Text('Top dealers', style: theme.textTheme.titleSmall),
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(14),
                child: Text('No sales in this period.'),
              ),
            for (final dealer in items)
              ListTile(
                dense: true,
                onTap: () => Get.toNamed<void>(
                  AppRoutes.dealerDetailFor(dealer.dealerId),
                ),
                title: Text(dealer.name),
                subtitle: Text(
                  '${dealer.bills} bill(s)'
                  '${dealer.outstanding > 0 ? '  ·  owes ${formatRupees(dealer.outstanding)}' : ''}',
                ),
                trailing: Text(
                  formatRupees(dealer.total),
                  style: theme.textTheme.titleSmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StaffSales extends StatelessWidget {
  const _StaffSales({required this.items});

  final List<StaffSale> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 2),
              child: Text('Sales by person', style: theme.textTheme.titleSmall),
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(14),
                child: Text('No sales in this period.'),
              ),
            for (final person in items)
              ListTile(
                dense: true,
                title: Text(
                  person.role == 'admin'
                      ? '${person.name} (owner)'
                      : person.name,
                ),
                subtitle: Text('${person.bills} bill(s)'),
                trailing: Text(
                  formatRupees(person.total),
                  style: theme.textTheme.titleSmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final actions = <(String, IconData, String)>[
      ('New bill', Icons.receipt_long, AppRoutes.newBill),
      ('Bills', Icons.list_alt, AppRoutes.bills),
      ('Payments', Icons.payments_outlined, AppRoutes.payments),
      ('Dealers', Icons.storefront_outlined, AppRoutes.dealers),
      (
        'To collect',
        Icons.account_balance_wallet_outlined,
        AppRoutes.outstanding,
      ),
      ('Low stock', Icons.inventory_2_outlined, AppRoutes.lowStock),
      ('Staff', Icons.badge_outlined, AppRoutes.staffApproval),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final action in actions)
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Get.toNamed<void>(action.$3),
              icon: Icon(action.$2),
              label: Text(action.$1),
            ),
        ],
      ),
    );
  }
}
