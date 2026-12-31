import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/staff/controllers/staff_approval_controller.dart';
import 'package:shivam_electricals/features/staff/models/staff_request.dart';

class StaffApprovalView extends GetView<StaffApprovalController> {
  const StaffApprovalView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff access requests'),
        actions: [
          IconButton(
            onPressed: controller.loadRequests,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AppBackground(
        child: Obx(() {
          switch (controller.status.value) {
            case ViewStatus.idle:
            case ViewStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case ViewStatus.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        controller.errorMessage.value ??
                            'Could not load staff requests.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: controller.loadRequests,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            case ViewStatus.empty:
              return const Center(child: Text('No pending staff requests.'));
            case ViewStatus.success:
              if (controller.stores.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No active stores are assigned to this admin account.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.loadRequests,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.pendingRequests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _RequestCard(
                      request: controller.pendingRequests[index],
                      controller: controller,
                    );
                  },
                ),
              );
          }
        }),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.controller});

  final StaffRequest request;
  final StaffApprovalController controller;

  Future<void> _reject() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Reject this request?'),
        content: const Text('The person can register again.'),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.reject(request);
  }

  @override
  Widget build(BuildContext context) {
    final contact = request.email ?? request.phone ?? 'No contact provided';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(request.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(contact),
            const SizedBox(height: 16),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedStoreIds[request.id],
                decoration: const InputDecoration(
                  labelText: 'Assign store',
                  border: OutlineInputBorder(),
                ),
                items: controller.stores
                    .map(
                      (store) => DropdownMenuItem<String>(
                        value: store.id,
                        child: Text(store.name),
                      ),
                    )
                    .toList(),
                onChanged: controller.busy.value
                    ? null
                    : (storeId) => controller.selectStore(request.id, storeId),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: controller.busy.value ? null : _reject,
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: controller.busy.value
                          ? null
                          : () => controller.approve(request),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
