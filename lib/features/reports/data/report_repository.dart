import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/network/api_endpoints.dart';
import 'package:shivam_electricals/core/network/paginated.dart';
import 'package:shivam_electricals/features/reports/data/models/report_models.dart';

class ReportRepository {
  ReportRepository(this._api);

  final ApiClient _api;

  Future<SummaryReport> summary(String from, String to) {
    return _api.get<SummaryReport>(
      ApiEndpoints.reportSummary,
      query: {'from': from, 'to': to},
      parse: (data) => SummaryReport.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<List<DailySale>> dailySales(String from, String to) {
    return _api.get<List<DailySale>>(
      ApiEndpoints.reportDaily,
      query: {'from': from, 'to': to},
      parse: (data) => ((data as Map<String, dynamic>)['days'] as List<dynamic>)
          .map((entry) => DailySale.fromJson(entry as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<TopDealer>> topDealers(String from, String to, {int limit = 5}) {
    return _api.get<List<TopDealer>>(
      ApiEndpoints.reportTopDealers,
      query: {'from': from, 'to': to, 'limit': limit},
      parse: (data) =>
          ((data as Map<String, dynamic>)['items'] as List<dynamic>)
              .map((entry) => TopDealer.fromJson(entry as Map<String, dynamic>))
              .toList(),
    );
  }

  Future<List<StaffSale>> staffSales(String from, String to) {
    return _api.get<List<StaffSale>>(
      ApiEndpoints.reportStaffSales,
      query: {'from': from, 'to': to},
      parse: (data) =>
          ((data as Map<String, dynamic>)['items'] as List<dynamic>)
              .map((entry) => StaffSale.fromJson(entry as Map<String, dynamic>))
              .toList(),
    );
  }

  Future<Paginated<OutstandingDealer>> outstanding({
    int page = 1,
    int limit = 30,
  }) {
    return _api.get<Paginated<OutstandingDealer>>(
      ApiEndpoints.reportOutstanding,
      query: {'page': page, 'limit': limit},
      parse: (data) => Paginated.fromJson(data, OutstandingDealer.fromJson),
    );
  }

  Future<MySummary> mySummary() {
    return _api.get<MySummary>(
      ApiEndpoints.reportMySummary,
      parse: (data) => MySummary.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Paginated<LowStockItem>> lowStock({int page = 1, int limit = 30}) {
    return _api.get<Paginated<LowStockItem>>(
      ApiEndpoints.stockLow,
      query: {'page': page, 'limit': limit},
      parse: (data) => Paginated.fromJson(data, LowStockItem.fromJson),
    );
  }
}
