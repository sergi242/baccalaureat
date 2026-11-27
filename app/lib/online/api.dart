import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error returned by the server. [code] is the server message, such as
/// `room_full` or `game_already_started`.
class ApiException implements Exception {
  ApiException(this.status, this.code);

  final int status;
  final String code;

  @override
  String toString() => 'ApiException($status, $code)';
}

/// REST client of the Laravel backend.
class Api {
  Api(this.baseUrl, {http.Client? client}) : _http = client ?? http.Client();

  final String baseUrl;
  final http.Client _http;
  String? token;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl/api/$path').replace(queryParameters: query);

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
  }) async {
    final request = http.Request(method, _uri(path, query))
      ..headers.addAll(_headers);
    if (body != null) request.body = jsonEncode(body);
    final response = await http.Response.fromStream(
      await _http.send(request).timeout(const Duration(seconds: 12)),
    );
    final text = utf8.decode(response.bodyBytes);
    final data = text.isEmpty ? null : jsonDecode(text);
    if (response.statusCode >= 400) {
      final code = data is Map && data['message'] is String
          ? data['message'] as String
          : 'http_${response.statusCode}';
      throw ApiException(response.statusCode, code);
    }
    return data;
  }

  Future<dynamic> get(String path, [Map<String, String>? query]) =>
      _send('GET', path, query: query);
  Future<dynamic> post(String path, [Object? body]) =>
      _send('POST', path, body: body ?? const {});
  Future<dynamic> patch(String path, Object body) =>
      _send('PATCH', path, body: body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  /// Pusher protocol channel authorization (`/api/broadcasting/auth`).
  Future<Map<String, dynamic>> authorizeChannel(
    String socketId,
    String channel,
  ) async => await post('broadcasting/auth', {
    'socket_id': socketId,
    'channel_name': channel,
  }) as Map<String, dynamic>;
}
