import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/network/api_endpoints.dart';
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
}
