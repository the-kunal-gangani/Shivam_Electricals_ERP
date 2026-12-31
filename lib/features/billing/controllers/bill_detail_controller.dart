import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/network/api_exception.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/core/utils/app_toast.dart';
import 'package:shivam_electricals/features/billing/data/bill_repository.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';
import 'package:shivam_electricals/features/billing/pdf/bill_pdf.dart';

class BillDetailController extends BaseController {
  BillDetailController(this._bills, this._session);

  final BillRepository _bills;
  final SessionService _session;

  final Rxn<BillDetail> detail = Rxn<BillDetail>();
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;

  List<StockWarning> warnings = const [];
  bool overLimit = false;
  bool convertedToDraft = false;
  late final String billId;

  bool get isOwner => _session.isAdmin;
  Bill? get bill => detail.value?.bill;
  bool get canCancel => isOwner && (bill?.isFinal ?? false);
  bool get canFinalize => isOwner && (bill?.isDraft ?? false);
  bool get canReturn => isOwner && (bill?.isFinal ?? false);
  bool get canShare {
    final current = bill;
    return current != null && !current.isDraft && current.total != null;
  }

  bool get canDelete {
    final current = bill;
    if (current == null || !current.isDraft) return false;
    return isOwner || current.createdBy == _session.user.value?.id;
  }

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

  Future<Bill?> _billWithShop() async {
    if (detail.value?.shop == null) await _refreshQuietly();
    return detail.value?.bill;
  }

  String _fileName(Bill current) =>
      '${current.number.replaceAll('/', '-')}.pdf';

  Future<void> sharePdf() async {
    await perform<bool>(() async {
      final current = await _billWithShop();
      if (current == null) return false;
      final bytes = await buildBillPdf(current, detail.value?.shop);
      await Printing.sharePdf(bytes: bytes, filename: _fileName(current));
      return true;
    });
  }

  Future<void> printPdf() async {
    await perform<bool>(() async {
      final current = await _billWithShop();
      if (current == null) return false;
      final bytes = await buildBillPdf(current, detail.value?.shop);
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: _fileName(current),
      );
      return true;
    });
  }

  Future<void> cancelBill(String reason) async {
    final result = await perform<CreateBillResult>(
      () => _bills.cancel(billId, reason),
      successMessage: 'Bill cancelled',
    );
    if (result == null) return;
    warnings = const [];
    overLimit = false;
    convertedToDraft = false;
    detail.value = BillDetail(bill: result.bill, shop: detail.value?.shop);
  }

  Future<bool> finalizeDraft({
    required String billType,
    required Map<String, double> rates,
  }) async {
    if (busy.value) return false;
    busy.value = true;
    fieldErrors.clear();
    try {
      final result = await _bills.finalize(
        billId,
        billType: billType,
        rates: rates,
      );
      warnings = result.warnings;
      overLimit = result.overLimit;
      convertedToDraft = false;
      detail.value = BillDetail(bill: result.bill, shop: detail.value?.shop);
      AppToast.success('Bill finalised');
      return true;
    } on ApiException catch (error) {
      fieldErrors.assignAll(error.fieldErrors);
      AppToast.error(error.message);
      return false;
    } catch (error) {
      AppToast.error(messageOf(error));
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<void> deleteDraft() async {
    final done = await perform<bool>(() async {
      await _bills.deleteDraft(billId);
      return true;
    }, successMessage: 'Draft deleted');
    if (done == true) Get.back<void>();
  }
}
