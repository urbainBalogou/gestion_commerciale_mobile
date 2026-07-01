import '../../../../core/network/api_client.dart';
import '../models/auth_models.dart';

class AuthRepository {
  AuthRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthSessionModel> login({
    required String identifier,
    required String password,
    required String deviceName,
  }) async {
    final response = await _apiClient.postMap(
      '/auth/login',
      body: {
        'identifier': identifier,
        'password': password,
        'device_name': deviceName,
      },
    );

    final data = Map<String, dynamic>.from(response['data'] as Map? ?? const {});
    return AuthSessionModel.fromResponse(data);
  }

  Future<AuthSessionModel> fetchSession(String token) async {
    final response = await _apiClient.getMap('/auth/me');
    final data = Map<String, dynamic>.from(response['data'] as Map? ?? const {});
    return AuthSessionModel.fromResponse(data, fallbackToken: token);
  }

  Future<AuthSessionModel> selectBoutique({
    required String token,
    required int boutiqueId,
  }) async {
    final response = await _apiClient.postMap(
      '/auth/boutiques/select',
      body: {
        'boutique_id': boutiqueId,
      },
    );

    final data = Map<String, dynamic>.from(response['data'] as Map? ?? const {});
    return AuthSessionModel.fromResponse(data, fallbackToken: token);
  }

  Future<void> logout() async {
    await _apiClient.postMap('/auth/logout');
  }
}
