import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/dealers/controllers/dealer_picker_controller.dart';
import 'package:shivam_electricals/features/dealers/views/dealer_form_sheet.dart';
import 'package:shivam_electricals/features/dealers/views/dealer_picker_view.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';

class DealerListView extends GetView<DealerPickerController> {
  const DealerListView({super.key});

  Future<void> _addDealer() async {
    final dealer = await Get.bottomSheet<Dealer>(
      DealerFormSheet(controller: controller),
      isScrollControlled: true,
    );
    if (dealer != null) {
      await controller.reload();
      controller.open(dealer);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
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
          emptyMessage: 'No dealers yet.',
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
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : const SizedBox.shrink(),
                  );
                }
                return DealerTile(
                  dealer: controller.items[index],
                  onTap: controller.open,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
