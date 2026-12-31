import 'package:get/get.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/session/permission.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/auth/data/auth_repository.dart';
import 'package:shivam_electricals/features/reports/data/models/report_models.dart';
import 'package:shivam_electricals/features/reports/data/report_repository.dart';

class StaffDashboardController extends BaseController {
  StaffDashboardController(this._reports, this._session, this._auth);

  final ReportRepository _reports;
  final SessionService _session;
  final AuthRepository _auth;

  final Rxn<MySummary> summary = Rxn<MySummary>();

  String get userName => _session.user.value?.name ?? '';
  bool get canPay => _session.can(Permission.recordPayments);
  bool get canBill =>
      _session.can(Permission.createWholesaleBill) ||
      _session.can(Permission.createDraftBill);
  bool get canSeeStock => _session.can(Permission.viewStock);

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  Future<void> reload() {
    return load(() async {
      summary.value = await _reports.mySummary();
    });
  }

  Future<void> logout() async {
    await perform<void>(
      () => _auth.logout(_session.refreshToken),
      showError: false,
    );
    await _session.clear();
  }
}
