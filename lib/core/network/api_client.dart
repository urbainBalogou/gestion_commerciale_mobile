import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../config/app_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient() {
    _client.baseUrl = _sanitizeBaseUrl(AppConfig.apiBaseUrl);
    _client.timeout = const Duration(seconds: 20);
    _client.httpClient.defaultContentType = 'application/json; charset=utf-8';
    _client.httpClient.addRequestModifier<dynamic>((request) {
      request.headers['Accept'] = 'application/json';
      if (_bearerToken != null && _bearerToken!.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $_bearerToken';
      }
      return request;
    });
  }

  final GetConnect _client = GetConnect();
  String? _bearerToken;
  VoidCallback? onUnauthorized;

  Future<Map<String, dynamic>> getMap(
    String endpoint, {
    Map<String, dynamic>? query,
  }) async {
    final response = await _client.get<dynamic>(endpoint, query: _compactQuery(query));
    return _asMap(response);
  }

  Future<Map<String, dynamic>> postMap(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? query,
  }) async {
    final response = await _client.post<dynamic>(
      endpoint,
      body,
      query: _compactQuery(query),
    );
    return _asMap(response);
  }

  Map<String, dynamic> _asMap(Response<dynamic> response) {
    if (response.hasError) {
      if (response.statusCode == 401) {
        onUnauthorized?.call();
      }

      throw ApiException(_messageFromResponse(response), statusCode: response.statusCode);
    }

    final body = response.body;

    if (body is Map<String, dynamic>) {
      return body;
    }

    if (body is Map) {
      return Map<String, dynamic>.from(body);
    }

    throw ApiException('Le serveur a renvoye une reponse inattendue.');
  }

  String _messageFromResponse(Response<dynamic> response) {
    final body = response.body;

    if (body is Map<String, dynamic>) {
      final directMessage = body['message'];
      if (directMessage is String && directMessage.trim().isNotEmpty) {
        return directMessage;
      }

      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }
      }
    }

    if (response.statusText != null && response.statusText!.trim().isNotEmpty) {
      return response.statusText!;
    }

    return 'Impossible de contacter le serveur.';
  }

  /// Uri n'accepte que des chaines en parametres de requete : un bool ou un
  /// int brut fait planter la construction de l'URL. On convertit donc tout
  /// en String, en ecartant les valeurs nulles ou vides.
  Map<String, dynamic>? _compactQuery(Map<String, dynamic>? query) {
    if (query == null) {
      return null;
    }

    final compacted = <String, String>{};

    query.forEach((key, value) {
      if (value == null) {
        return;
      }

      // Laravel interprete "1"/"0" comme des booleens (request->boolean()).
      final text = value is bool ? (value ? '1' : '0') : value.toString();

      if (text.isEmpty) {
        return;
      }

      compacted[key] = text;
    });

    return compacted.isEmpty ? null : compacted;
  }

  String _sanitizeBaseUrl(String url) {
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  void setBearerToken(String? token) {
    _bearerToken = token;
  }
}
