import 'package:get/get.dart';
import 'package:shivam_electricals/core/base/base_controller.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/features/auth/data/auth_repository.dart';
import 'package:shivam_electricals/features/reports/data/models/report_models.dart';
import 'package:shivam_electricals/features/reports/data/report_repository.dart';

enum DashboardRange { today, week, month }

class OwnerDashboardController extends BaseController {
  OwnerDashboardController(this._reports, this._session, this._auth);

  final ReportRepository _reports;
  final SessionService _session;
  final AuthRepository _auth;

  final Rx<DashboardRange> range = DashboardRange.today.obs;
  final Rxn<SummaryReport> summary = Rxn<SummaryReport>();
  final RxList<DailySale> lastWeek = <DailySale>[].obs;
  final RxList<TopDealer> topDealers = <TopDealer>[].obs;
  final RxList<StaffSale> staffSales = <StaffSale>[].obs;

  String get userName => _session.user.value?.name ?? '';

  String get rangeLabel => switch (range.value) {
    DashboardRange.today => 'Today',
    DashboardRange.week => 'Last 7 days',
    DashboardRange.month => 'This month',
  };

  @override
  void onInit() {
    super.onInit();
    ever<DashboardRange>(range, (_) => reload());
    reload();
  }

  String _iso(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)}';
  }

  Future<void> reload() {
    return load(() async {
      final now = DateTime.now();
      final today = _iso(now);
      final weekStart = _iso(now.subtract(const Duration(days: 6)));
      final from = switch (range.value) {
        DashboardRange.today => today,
        DashboardRange.week => weekStart,
        DashboardRange.month =>
          '${now.year}-${now.month.toString().padLeft(2, '0')}-01',
      };

      final summaryFuture = _reports.summary(from, today);
      final weekFuture = _reports.dailySales(weekStart, today);
      final dealersFuture = _reports.topDealers(from, today, limit: 5);
      final staffFuture = _reports.staffSales(from, today);

      summary.value = await summaryFuture;
      lastWeek.assignAll(await weekFuture);
      topDealers.assignAll(await dealersFuture);
      staffSales.assignAll(await staffFuture);
    });
  }

  void setRange(DashboardRange value) => range.value = value;

  Future<void> logout() async {
    await perform<void>(
      () => _auth.logout(_session.refreshToken),
      showError: false,
    );
    await _session.clear();
  }
}
