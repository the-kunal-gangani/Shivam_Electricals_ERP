import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/network/api_endpoints.dart';
import 'package:shivam_electricals/core/network/paginated.dart';
import 'package:shivam_electricals/features/billing/data/models/bill.dart';
import 'package:shivam_electricals/features/payments/data/models/payment.dart';

class PaymentRepository {
  PaymentRepository(this._api);

  final ApiClient _api;

  Future<PaymentResult> record({
    required String dealerId,
    required double amount,
    required double discount,
    required String mode,
    String? reference,
    String? note,
    String? receivedOn,
  }) {
    final cleanReference = reference?.trim() ?? '';
    final cleanNote = note?.trim() ?? '';
    return _api.post<PaymentResult>(
      ApiEndpoints.payments,
      body: {
        'dealerId': dealerId,
        'amount': amount,
        'discount': discount,
        'mode': mode,
        if (cleanReference.isNotEmpty) 'reference': cleanReference,
        if (cleanNote.isNotEmpty) 'note': cleanNote,
        'receivedOn': ?receivedOn,
      },
      parse: (data) => PaymentResult.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Payment> get(String id) {
    return _api.get<Payment>(
      '${ApiEndpoints.payments}/$id',
      parse: (data) => Payment.fromJson(
        (data as Map<String, dynamic>)['payment'] as Map<String, dynamic>,
      ),
    );
  }

  Future<Paginated<Payment>> list({
    String? status,
    int page = 1,
    int limit = 20,
  }) {
    return _api.get<Paginated<Payment>>(
      ApiEndpoints.payments,
      query: {
        'page': page,
        'limit': limit,
        'status': ?status,
      },
      parse: (data) => Paginated.fromJson(data, Payment.fromJson),
    );
  }

  Future<PaymentResult> voidPayment(String id, String reason) {
    return _api.post<PaymentResult>(
      '${ApiEndpoints.payments}/$id/void',
      body: {'reason': reason},
      parse: (data) =>
          PaymentResult.fromJson({...(data as Map<String, dynamic>)}),
    );
  }

  Future<BillShop> shop() async {
    try {
      return await _api.get<BillShop>(
        ApiEndpoints.billShop,
        parse: (data) => BillShop.fromJson(data as Map<String, dynamic>),
      );
    } catch (_) {
      return const BillShop(
        name: 'Shivam Electricals',
        address: '',
        phone: '',
        billTitle: 'Bill',
      );
    }
  }
}
