import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants.dart';
import 'app_exception.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 20);

  Uri _uri(String path) {
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse('${AppConstants.baseUrl}/$cleanPath');
  }

  Map<String, String> _headers({String? token}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'X-Auth-Token': token,
    };
  }

  dynamic _handleResponse(http.Response response) {
    Map<String, dynamic> result;

    try {
      result = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw AppException(
        'Respons server tidak valid. Periksa konfigurasi PHP API.',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        result['success'] != true) {
      throw AppException(result['message']?.toString() ?? 'Permintaan gagal.');
    }

    return result['data'];
  }

  Future<dynamic> get(String path, {String? token}) async {
    try {
      final response = await http
          .get(_uri(path), headers: _headers(token: token))
          .timeout(_timeout);

      return _handleResponse(response);
    } on TimeoutException {
      throw AppException('Koneksi ke server terlalu lama.');
    } on http.ClientException {
      throw AppException('Tidak dapat terhubung ke server.');
    }
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic> body = const {},
    String? token,
  }) async {
    try {
      final response = await http
          .post(
            _uri(path),
            headers: _headers(token: token),
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      return _handleResponse(response);
    } on TimeoutException {
      throw AppException('Koneksi ke server terlalu lama.');
    } on http.ClientException {
      throw AppException('Tidak dapat terhubung ke server.');
    }
  }
}
