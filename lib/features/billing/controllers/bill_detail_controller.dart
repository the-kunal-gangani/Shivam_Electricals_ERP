import 'package:get/get.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/features/billing/data/bill_repository.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';

class BillDetailController extends BaseController {
  BillDetailController(this._bills);

  final BillRepository _bills;

  final Rxn<BillDetail> detail = Rxn<BillDetail>();

  List<StockWarning> warnings = const [];
  bool overLimit = false;
  bool convertedToDraft = false;
  late final String billId;

  @override
  void onInit() {
    super.onInit();
    billId = Get.parameters['id'] ?? '';
    final args = Get.arguments;
    if (args is CreateBillResult) {
      warnings = args.warnings;
      overLimit = args.overLimit;
      convertedToDraft = args.convertedToDraft;
      detail.value = BillDetail(bill: args.bill);
      status.value = ViewStatus.success;
      _refreshQuietly();
    } else {
      reload();
    }
  }

  Future<void> reload() {
    return load(() async {
      detail.value = await _bills.get(billId);
    });
  }

  Future<void> _refreshQuietly() async {
    try {
      detail.value = await _bills.get(billId);
    } catch (_) {
      return;
    }
  }
}
