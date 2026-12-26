import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/network/api_endpoints.dart';
import 'package:shivam_electricals/core/network/paginated.dart';
import 'package:shivam_electricals/features/products/data/models/product.dart';


class ProductRepository {
  ProductRepository(this._api);

  final ApiClient _api;

  Future<Paginated<Product>> search({
    String query = '',
    int page = 1,
    int limit = 20,
  }) {
    final text = query.trim();
    return _api.get<Paginated<Product>>(
      ApiEndpoints.products,
      query: {
        'page': page,
        'limit': limit,
        if (text.isNotEmpty) 'search': text,
      },
      parse: (data) => Paginated.fromJson(data, Product.fromJson),
    );
  }
}
