import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/network/api_endpoints.dart';
import 'package:shivam_electricals/core/network/paginated.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';
import 'package:shivam_electricals/features/dealers/data/models/ledger_entry.dart';


class DealerRepository {
  DealerRepository(this._api);

  final ApiClient _api;

  Future<Paginated<Dealer>> search({
    String query = '',
    int page = 1,
    int limit = 20,
  }) {
    final text = query.trim();
    return _api.get<Paginated<Dealer>>(
      ApiEndpoints.dealers,
      query: {
        'page': page,
        'limit': limit,
        if (text.isNotEmpty) 'search': text,
      },
      parse: (data) => Paginated.fromJson(data, Dealer.fromJson),
    );
  }

  Future<Dealer> get(String id) {
    return _api.get<Dealer>(
      '${ApiEndpoints.dealers}/$id',
      parse: (data) => Dealer.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<DealerTypes> types() {
    return _api.get<DealerTypes>(
      ApiEndpoints.dealerTypes,
      parse: (data) => DealerTypes.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Dealer> create({
    required String name,
    required String dealerType,
    String? phone,
  }) {
    final cleanPhone = phone?.trim() ?? '';
    return _api.post<Dealer>(
      ApiEndpoints.dealers,
      body: {
        'name': name,
        'dealerType': dealerType,
        if (cleanPhone.isNotEmpty) 'phone': cleanPhone,
      },
      parse: (data) => Dealer.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Paginated<LedgerEntry>> ledger(
    String id, {
    int page = 1,
    int limit = 30,
  }) {
    return _api.get<Paginated<LedgerEntry>>(
      '${ApiEndpoints.dealers}/$id/ledger',
      query: {'page': page, 'limit': limit},
      parse: (data) => Paginated.fromJson(data, LedgerEntry.fromJson),
    );
  }

  Future<Dealer> setOpeningBalance(
    String id, {
    required double amount,
    String? note,
  }) {
    final text = note?.trim() ?? '';
    return _api.post<Dealer>(
      '${ApiEndpoints.dealers}/$id/opening-balance',
      body: {'amount': amount, if (text.isNotEmpty) 'note': text},
      parse: (data) => Dealer.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Dealer> addAdjustment(
    String id, {
    required double amount,
    required String note,
  }) {
    return _api.post<Dealer>(
      '${ApiEndpoints.dealers}/$id/adjustments',
      body: {'amount': amount, 'note': note},
      parse: (data) => Dealer.fromJson(data as Map<String, dynamic>),
    );
  }
}
