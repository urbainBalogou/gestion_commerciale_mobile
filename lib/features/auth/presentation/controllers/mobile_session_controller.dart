import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/session_storage.dart';
import '../../data/models/auth_models.dart';
import '../../data/repositories/auth_repository.dart';

class MobileSessionController extends GetxController {
  MobileSessionController(
    this._authRepository,
    this._sessionStorage,
    this._apiClient,
  );

  final AuthRepository _authRepository;
  final SessionStorage _sessionStorage;
  final ApiClient _apiClient;

  final session = Rxn<AuthSessionModel>();
  final isBootstrapping = true.obs;

  bool get isAuthenticated => session.value != null;
  AuthSessionModel? get currentSession => session.value;
  AuthUserModel? get currentUser => session.value?.user;
  BoutiqueAccessModel? get currentBoutique => session.value?.currentBoutique;
  List<BoutiqueAccessModel> get boutiques => session.value?.boutiques ?? const [];

  @override
  void onInit() {
    super.onInit();
    _apiClient.onUnauthorized = handleUnauthorized;
  }

  Future<void> bootstrap() async {
    isBootstrapping.value = true;

    final storedSession = await _sessionStorage.readSession();

    if (storedSession == null) {
      _apiClient.setBearerToken(null);
      session.value = null;
      isBootstrapping.value = false;
      return;
    }

    _apiClient.setBearerToken(storedSession.token);
    session.value = storedSession;

    try {
      final refreshedSession = await _authRepository.fetchSession(storedSession.token);
      await _applySession(refreshedSession, persist: true);
    } on ApiException {
      await clearSession();
    } finally {
      isBootstrapping.value = false;
    }
  }

  Future<AuthSessionModel> login({
    required String identifier,
    required String password,
    required String deviceName,
  }) async {
    final authenticatedSession = await _authRepository.login(
      identifier: identifier,
      password: password,
      deviceName: deviceName,
    );

    await _applySession(authenticatedSession, persist: true);
    return authenticatedSession;
  }

  Future<AuthSessionModel> selectBoutique(int boutiqueId) async {
    final activeSession = session.value;

    if (activeSession == null) {
      throw ApiException('Aucune session mobile active.');
    }

    final updatedSession = await _authRepository.selectBoutique(
      token: activeSession.token,
      boutiqueId: boutiqueId,
    );

    await _applySession(updatedSession, persist: true);
    return updatedSession;
  }

  Future<void> logout() async {
    try {
      if (session.value != null) {
        await _authRepository.logout();
      }
    } on ApiException {
      // La session locale doit être supprimée même si le serveur ne répond plus.
    } finally {
      await clearSession();
    }
  }

  Future<void> clearSession() async {
    session.value = null;
    _apiClient.setBearerToken(null);
    await _sessionStorage.clear();
  }

  void handleUnauthorized() {
    clearSession();

    if (Get.currentRoute != AppRoutes.login) {
      Get.offAllNamed(AppRoutes.login);
      Get.snackbar('Session expirée', 'Reconnectez-vous pour continuer.');
    }
  }

  Future<void> _applySession(
    AuthSessionModel authenticatedSession, {
    required bool persist,
  }) async {
    session.value = authenticatedSession;
    _apiClient.setBearerToken(authenticatedSession.token);

    if (persist) {
      await _sessionStorage.writeSession(authenticatedSession);
    }
  }
}
