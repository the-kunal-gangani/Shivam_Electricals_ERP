import 'package:shivam_electricals/core/base/paged_list_controller.dart';
import 'package:shivam_electricals/core/network/paginated.dart';
import 'package:shivam_electricals/features/reports/data/models/report_models.dart';
import 'package:shivam_electricals/features/reports/data/report_repository.dart';

class LowStockController extends PagedListController<LowStockItem> {
  LowStockController(this._reports);

  final ReportRepository _reports;

  @override
  Future<Paginated<LowStockItem>> fetch(int page) =>
      _reports.lowStock(page: page);
}
