import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/network/api_endpoints.dart';
import 'package:shivam_electricals/features/staff/models/staff_request.dart';
import 'package:shivam_electricals/features/staff/models/store_option.dart';

class StaffManagementRepository {
  StaffManagementRepository(this._api);

  final ApiClient _api;

  Future<List<StaffRequest>> getPendingRequests() {
    return _api.get<List<StaffRequest>>(
      ApiEndpoints.staff,
      query: {'status': 'pending', 'limit': 100},
      parse: (data) {
        final items = (data as Map<String, dynamic>)['items'] as List<dynamic>;
        return items
            .map((item) => StaffRequest.fromJson(item as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<List<StoreOption>> getStores() {
    return _api.get<List<StoreOption>>(
      ApiEndpoints.stores,
      parse: (data) => (data as List<dynamic>)
          .map((item) => StoreOption.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> approveRequest({
    required String staffId,
    required String storeId,
  }) {
    return _api.post<void>(
      '${ApiEndpoints.staff}/$staffId/approve',
      body: {'storeId': storeId},
      parse: (_) {},
    );
  }

  Future<void> reject(String id) {
    return _api.post<void>(ApiEndpoints.rejectStaff(id), parse: (_) {});
  }
}
