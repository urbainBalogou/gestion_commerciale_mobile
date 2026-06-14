import '../../../../core/network/api_client.dart';
import '../models/catalog_models.dart';

class CatalogRepository {
  CatalogRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ProductModel>> fetchProducts({
    String? search,
    bool stockOnly = true,
    int limit = 40,
  }) async {
    final response = await _apiClient.getMap(
      '/catalog/products',
      query: {
        'search': search,
        'stock_only': stockOnly,
        'limit': limit,
      },
    );

    final products = (response['data'] as List<dynamic>? ?? const []);

    return products
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<ClientModel>> fetchClients({
    String? search,
    int limit = 40,
  }) async {
    final response = await _apiClient.getMap(
      '/catalog/clients',
      query: {
        'search': search,
        'limit': limit,
      },
    );

    final clients = (response['data'] as List<dynamic>? ?? const []);

    return clients
        .map((item) => ClientModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
