import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/base/paged_list_controller.dart';
import 'package:shivam_electricals/core/network/paginated.dart';
import 'package:shivam_electricals/features/reports/data/models/report_models.dart';
import 'package:shivam_electricals/features/reports/data/report_repository.dart';

class OutstandingController extends PagedListController<OutstandingDealer> {
  OutstandingController(this._reports);

  final ReportRepository _reports;

  @override
  Future<Paginated<OutstandingDealer>> fetch(int page) =>
      _reports.outstanding(page: page);

  Future<void> open(OutstandingDealer dealer) async {
    await Get.toNamed<void>(AppRoutes.dealerDetailFor(dealer.dealerId));
    await reload();
  }
}
