import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../errors/app_exception.dart';

class ApiClient {
  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  Future<dynamic> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    if (ApiConfig.apiKey.isEmpty) {
      throw const AppException(
        AppErrorType.missingApiKey,
        'API-ключ не настроен',
      );
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: queryParameters);

    late final http.Response response;

    try {
      response = await _client
          .get(
            uri,
            headers: {
              'x-api-key': ApiConfig.apiKey,
              'Accept': 'application/json',
            },
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const AppException(
        AppErrorType.timeout,
        'Сервер не ответил вовремя',
      );
    } on SocketException {
      throw const AppException(
        AppErrorType.network,
        'Не удалось подключиться к серверу',
      );
    } on http.ClientException {
      throw const AppException(AppErrorType.network, 'Ошибка сетевого запроса');
    }

    _checkStatusCode(response.statusCode);

    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const AppException(
        AppErrorType.invalidResponse,
        'Сервер вернул некорректные данные',
      );
    }
  }

  void _checkStatusCode(int statusCode) {
    if (statusCode == 401 || statusCode == 403) {
      throw const AppException(
        AppErrorType.unauthorized,
        'Не удалось авторизоваться в TheCatAPI',
      );
    }

    if (statusCode >= 500) {
      throw const AppException(
        AppErrorType.server,
        'Сервер временно недоступен',
      );
    }

    if (statusCode < 200 || statusCode >= 300) {
      throw const AppException(
        AppErrorType.invalidResponse,
        'Не удалось загрузить данные',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
