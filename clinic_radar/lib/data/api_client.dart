import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.status = 0, this.body});

  final String message;
  final int status;
  final Map<String, dynamic>? body;

  bool get offline => status == 0;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;
  String? token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Token $token',
      };

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${AppConfig.apiBase}$path').replace(queryParameters: query);

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, [Object? body]) => _send(
        () => _http.post(_uri(path), headers: _headers, body: jsonEncode(body ?? {})),
      );

  Future<dynamic> patch(String path, Object body) => _send(
        () => _http.patch(_uri(path), headers: _headers, body: jsonEncode(body)),
      );

  Future<String> text(String path, {Map<String, String>? query}) async {
    try {
      final response = await _http.get(_uri(path, query), headers: _headers).timeout(AppConfig.timeout);
      if (response.statusCode < 300) return response.body;
      throw ApiException('Export failed (${response.statusCode})', status: response.statusCode);
    } on TimeoutException {
      throw const ApiException('The server took too long to answer.');
    } on http.ClientException {
      throw const ApiException('You are offline or the server is unreachable.');
    }
  }

  Future<List<dynamic>> list(String path, {Map<String, String>? query}) async {
    final data = await get(path, query: query);
    return data is Map ? data['results'] as List : data as List;
  }

  String? _firstError(Map<String, dynamic>? map) {
    final value = map?.values.firstOrNull;
    return value is List && value.isNotEmpty ? '${value.first}' : null;
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(AppConfig.timeout);
      final body = response.body.isEmpty ? null : jsonDecode(response.body);
      if (response.statusCode < 300) return body;
      final map = body is Map<String, dynamic> ? body : null;
      final detail = map?['detail'] ?? _firstError(map) ?? 'Request failed (${response.statusCode})';
      throw ApiException('$detail', status: response.statusCode, body: map);
    } on TimeoutException {
      throw const ApiException('The server took too long to answer.');
    } on http.ClientException {
      throw const ApiException('You are offline or the server is unreachable.');
    } on FormatException {
      throw const ApiException('The server sent an unexpected answer.', status: 500);
    }
  }
}
