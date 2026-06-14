import '../../../../core/network/api_client.dart';
import '../models/dashboard_summary_model.dart';

class DashboardRepository {
  DashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<DashboardSummaryModel> fetchDashboard({
    String period = 'month',
    String? dateFrom,
    String? dateTo,
  }) async {
    final response = await _apiClient.getMap(
      '/statistics/dashboard',
      query: {
        'period': period,
        'date_from': dateFrom,
        'date_to': dateTo,
      },
    );

    final data = Map<String, dynamic>.from(response['data'] as Map? ?? const {});

    return DashboardSummaryModel.fromJson(data);
  }
}
