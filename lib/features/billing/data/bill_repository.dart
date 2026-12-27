import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/network/api_endpoints.dart';
import 'package:shivam_electricals/core/network/paginated.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';
import 'package:shivam_electricals/features/billing/data/models/cart_line.dart';

class BillRepository {
  BillRepository(this._api);

  final ApiClient _api;

  Future<CreateBillResult> create({
    required String dealerId,
    required List<CartLine> lines,
    required String billType,
    required bool asDraft,
    String? note,
    required bool sendRates,
  }) {
    final text = note?.trim() ?? '';
    return _api.post<CreateBillResult>(
      ApiEndpoints.bills,
      body: {
        'dealerId': dealerId,
        'billType': billType,
        'asDraft': asDraft,
        if (text.isNotEmpty) 'note': text,
        'items': [
          for (final line in lines)
            {
              'productId': line.product.id,
              'variantId': line.variant.id,
              'qty': line.qty,
              if (sendRates && line.customRate != null) 'rate': line.customRate,
            },
        ],
      },
      parse: (data) => CreateBillResult.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<BillDetail> get(String id) {
    return _api.get<BillDetail>(
      '${ApiEndpoints.bills}/$id',
      parse: (data) => BillDetail.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Paginated<BillSummary>> list({
    String? status,
    String query = '',
    int page = 1,
    int limit = 20,
  }) {
    final text = query.trim();
    return _api.get<Paginated<BillSummary>>(
      ApiEndpoints.bills,
      query: {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (text.isNotEmpty) 'search': text,
      },
      parse: (data) => Paginated.fromJson(data, BillSummary.fromJson),
    );
  }

  Future<CreateBillResult> finalize(
    String id, {
    required String billType,
    required Map<String, double> rates,
  }) {
    return _api.post<CreateBillResult>(
      '${ApiEndpoints.bills}/$id/finalize',
      body: {
        'billType': billType,
        'rates': [
          for (final entry in rates.entries)
            {'itemId': entry.key, 'rate': entry.value},
        ],
      },
      parse: (data) => CreateBillResult.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<CreateBillResult> cancel(String id, String reason) {
    return _api.post<CreateBillResult>(
      '${ApiEndpoints.bills}/$id/cancel',
      body: {'reason': reason},
      parse: (data) => CreateBillResult.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> deleteDraft(String id) {
    return _api.delete<void>('${ApiEndpoints.bills}/$id', parse: (_) {});
  }
}
