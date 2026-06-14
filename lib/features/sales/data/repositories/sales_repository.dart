import '../../../../core/network/api_client.dart';
import '../models/sales_models.dart';

class SalesRepository {
  SalesRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<SaleModel>> fetchSales({
    String? status,
    String? search,
    int perPage = 30,
  }) async {
    final response = await _apiClient.getMap(
      '/sales',
      query: {
        'statut': status,
        'search': search,
        'per_page': perPage,
      },
    );

    final sales = (response['data'] as List<dynamic>? ?? const []);

    return sales
        .map((item) => SaleModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<SaleModel> fetchSaleDetails(int id) async {
    final response = await _apiClient.getMap('/sales/$id');
    return SaleModel.fromJson(Map<String, dynamic>.from(response['data'] as Map? ?? const {}));
  }

  Future<SaleModel> createSale(CreateSalePayload payload) async {
    final response = await _apiClient.postMap('/sales', body: payload.toJson());
    return SaleModel.fromJson(Map<String, dynamic>.from(response['data'] as Map? ?? const {}));
  }

  Future<SaleModel> addPayment(int saleId, CreatePaymentPayload payload) async {
    final response = await _apiClient.postMap('/sales/$saleId/payments', body: payload.toJson());
    return SaleModel.fromJson(Map<String, dynamic>.from(response['data'] as Map? ?? const {}));
  }
}
