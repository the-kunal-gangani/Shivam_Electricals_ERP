import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/network/api_exception.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';
import 'package:shivam_electricals/features/returns/data/models/return_result.dart';
import 'package:shivam_electricals/features/returns/data/return_repository.dart';

class ReturnFormController extends BaseController {
  ReturnFormController(this._returns);

  final ReturnRepository _returns;

  Bill? bill;
  final RxList<int> qtys = <int>[].obs;
  final RxList<double> rates = <double>[].obs;
  final RxString outcome = 'credit'.obs;
  final RxBool restock = true.obs;
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;
  final TextEditingController reason = TextEditingController();

  bool get hasSelection => qtys.any((value) => value > 0);

  double get total {
    var sum = 0.0;
    for (var index = 0; index < qtys.length; index++) {
      sum += qtys[index] * rates[index];
    }
    return sum;
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Bill) {
      bill = args;
      qtys.assignAll(List<int>.filled(args.items.length, 0));
      rates.assignAll(args.items.map((item) => item.rate ?? 0));
      status.value = ViewStatus.success;
    } else {
      errorMessage.value = 'Open this screen from a bill.';
      status.value = ViewStatus.error;
    }
  }

  void changeQty(int index, int delta) {
    final max = bill!.items[index].qty;
    qtys[index] = (qtys[index] + delta).clamp(0, max);
    fieldErrors.remove('items.$index');
  }

  void setRate(int index, double rate) {
    rates[index] = rate;
  }

  Future<void> submit() async {
    final current = bill;
    if (current == null || busy.value) return;
    if (!hasSelection) {
      AppToast.error('Choose how many of at least one item are coming back.');
      return;
    }
    if (reason.text.trim().length < 3) {
      AppToast.error('Write a short reason for the return.');
      return;
    }

    final isReplacement = outcome.value == 'replacement';
    final items = <Map<String, dynamic>>[];
    final positions = <int>[];
    for (var index = 0; index < current.items.length; index++) {
      if (qtys[index] == 0) continue;
      final item = current.items[index];
      positions.add(index);
      items.add({
        'productId': item.productId,
        'variantId': item.variantId,
        'qty': qtys[index],
        if (!isReplacement) 'rate': rates[index],
      });
    }
    final replacementItems = isReplacement
        ? [
            for (final position in positions)
              {
                'productId': current.items[position].productId,
                'variantId': current.items[position].variantId,
                'qty': qtys[position],
              },
          ]
        : <Map<String, dynamic>>[];

    busy.value = true;
    fieldErrors.clear();
    try {
      final result = await _returns.create(
        dealerId: current.dealerId,
        billId: current.id,
        outcome: outcome.value,
        restock: restock.value,
        reason: reason.text.trim(),
        items: items,
        replacementItems: replacementItems,
      );
      await _showResult(result);
      Get.back<void>();
    } on ApiException catch (error) {
      for (final entry in error.fieldErrors.entries) {
        final match = RegExp(r'^items\.(\d+)$').firstMatch(entry.key);
        if (match != null) {
          final submitted = int.parse(match.group(1)!);
          if (submitted < positions.length) {
            fieldErrors['items.${positions[submitted]}'] = entry.value;
          }
        }
      }
      AppToast.error(error.message);
    } catch (error) {
      AppToast.error(messageOf(error));
    } finally {
      busy.value = false;
    }
  }

  Future<void> _showResult(ReturnResult result) {
    final balance = formatRupees(result.dealerBalance);
    final text = switch (result.outcome) {
      'credit' =>
        '${formatRupees(result.total)} was taken off the dealer\'s balance.\nBalance is now $balance.',
      'refund' =>
        'A refund of ${formatRupees(result.total)} is recorded as handed back.\nThe dealer\'s balance stays at $balance.',
      _ =>
        'The replacement is recorded. No money moved.\nThe dealer\'s balance stays at $balance.',
    };
    final warnings = [
      for (final warning in result.warnings)
        '${warning.name} is now at ${warning.stockQty} in stock.',
    ];

    return Get.dialog<void>(
      AlertDialog(
        title: Text('Return ${result.returnNo} saved'),
        content: Text([text, ...warnings].join('\n\n')),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () => Get.back<void>(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void onClose() {
    reason.dispose();
    super.onClose();
  }
}
