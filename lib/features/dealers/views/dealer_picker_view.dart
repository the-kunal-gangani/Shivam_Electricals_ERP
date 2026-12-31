import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/dealers/controllers/dealer_picker_controller.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';
import 'package:shivam_electricals/features/dealers/views/dealer_form_sheet.dart';

class DealerPickerView extends GetView<DealerPickerController> {
  const DealerPickerView({super.key});

  Future<void> _addDealer() async {
    final dealer = await Get.bottomSheet<Dealer>(
      DealerFormSheet(controller: controller),
      isScrollControlled: true,
    );
    if (dealer != null) controller.select(dealer);
  }

  void open(Dealer dealer) {
    Get.toNamed<void>(AppRoutes.dealerDetailFor(dealer.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          onChanged: (value) => controller.query.value = value,
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          decoration: const InputDecoration(
            hintText: 'Search dealer name or phone',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addDealer,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('New dealer'),
      ),
      body: AppBackground(
        child: StateView(
          controller: controller,
          onRetry: controller.reload,
          emptyMessage: 'No dealers found. Tap "New dealer" to add one.',
          builder: () => ListView.separated(
            controller: controller.scroll,
            padding: const EdgeInsets.only(bottom: 96),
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
                      : const SizedBox.shrink(),
                );
              }
              return DealerTile(
                dealer: controller.items[index],
                onTap: controller.select,
              );
            },
          ),
        ),
      ),
    );
  }
}

class DealerTile extends StatelessWidget {
  const DealerTile({super.key, required this.dealer, required this.onTap});

  final Dealer dealer;
  final void Function(Dealer dealer) onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = [
      dealer.dealerTypeLabel,
      if (dealer.phone != null) dealer.phone!,
    ].join('  ·  ');

    return ListTile(
      onTap: () => onTap(dealer),
      title: Text(dealer.name),
      subtitle: Text(subtitle),
      trailing: dealer.balance > 0
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatRupees(dealer.balance),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: dealer.overLimit
                        ? AppColors.error
                        : AppColors.textSecondary,
                  ),
                ),
                Text(
                  dealer.overLimit ? 'Over limit' : 'Due',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: dealer.overLimit
                        ? AppColors.error
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            )
          : null,
    );
  }
}
