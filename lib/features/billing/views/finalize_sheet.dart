import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/billing/controllers/bill_detail_controller.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';

class FinalizeSheet extends StatefulWidget {
  const FinalizeSheet({
    super.key,
    required this.controller,
    required this.bill,
  });

  final BillDetailController controller;
  final Bill bill;

  @override
  State<FinalizeSheet> createState() => _FinalizeSheetState();
}

class _FinalizeSheetState extends State<FinalizeSheet> {
  late final List<TextEditingController> _rates;
  late String _billType;

  @override
  void initState() {
    super.initState();
    _rates = [
      for (final item in widget.bill.items)
        TextEditingController(
          text: item.rate == null ? '' : item.rate!.toStringAsFixed(2),
        ),
    ];
    _billType = widget.bill.billType;
  }

  @override
  void dispose() {
    for (final controller in _rates) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final rates = <String, double>{};
    for (var index = 0; index < _rates.length; index++) {
      final text = _rates[index].text.trim();
      if (text.isEmpty) continue;
      final value = double.tryParse(text);
      if (value == null ||
          value < 0 ||
          (value * 100 - (value * 100).round()).abs() > 1e-6) {
        AppToast.error('Check the rate on line ${index + 1}.');
        return;
      }
      rates[widget.bill.items[index].id] = value;
    }
    final done = await widget.controller.finalizeDraft(
      billType: _billType,
      rates: rates,
    );
    if (done) Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Set rates and finalise', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Leave a rate blank to use the item\'s default rate.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment<String>(
                  value: 'wholesale',
                  label: Text('Wholesale'),
                ),
                ButtonSegment<String>(value: 'retail', label: Text('Retail')),
              ],
              selected: {_billType},
              onSelectionChanged: (selection) =>
                  setState(() => _billType = selection.first),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: Obx(
                () => ListView.separated(
                  shrinkWrap: true,
                  itemCount: widget.bill.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = widget.bill.items[index];
                    return TextField(
                      controller: _rates[index],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: '${item.name}  ×  ${item.qty}',
                        hintText: 'Default rate',
                        prefixText: '₹ ',
                        errorText: controller.fieldErrors['items.$index'],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => FilledButton(
                onPressed: controller.busy.value ? null : _submit,
                child: controller.busy.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Finalise bill'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
