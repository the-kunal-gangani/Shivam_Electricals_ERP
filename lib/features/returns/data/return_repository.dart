import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/network/api_endpoints.dart';
import 'package:shivam_electricals/features/returns/data/models/return_result.dart';

class ReturnRepository {
  ReturnRepository(this._api);

  final ApiClient _api;

  Future<ReturnResult> create({
    required String dealerId,
    required String billId,
    required String outcome,
    required bool restock,
    required String reason,
    required List<Map<String, dynamic>> items,
    required List<Map<String, dynamic>> replacementItems,
  }) {
    return _api.post<ReturnResult>(
      ApiEndpoints.returns,
      body: {
        'dealerId': dealerId,
        'billId': billId,
        'outcome': outcome,
        'restock': restock,
        'reason': reason,
        'items': items,
        'replacementItems': replacementItems,
      },
      parse: (data) => ReturnResult.fromJson(data as Map<String, dynamic>),
    );
  }
}
