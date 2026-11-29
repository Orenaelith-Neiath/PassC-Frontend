import 'dart:convert';

import 'package:http/http.dart' as http;

import '../features/auth/auth_controller.dart';

/// Cliente para las rutas privadas. Añade el Bearer y, ante un 401, renueva
/// la sesión una vez y repite la petición.
///
/// Los errores de red (ClientException, TimeoutException) se propagan: quien
/// llama decide qué mostrar.
class ApiClient {
  ApiClient({
    required this.apiBase,
    required this.auth,
    required this._client,
  });

  final String apiBase;
  final AuthController auth;
  final http.Client _client;

  static const _timeout = Duration(seconds: 15);

  Future<http.Response> get(String path) => _send('GET', path);
  Future<http.Response> patch(String path, Object body) =>
      _send('PATCH', path, body);
  Future<http.Response> put(String path, [Object? body]) =>
      _send('PUT', path, body);
  Future<http.Response> delete(String path) => _send('DELETE', path);

  Future<http.Response> _send(String method, String path, [Object? json]) async {
    final used = auth.accessToken;
    final res = await _once(method, path, json);
    if (res.statusCode != 401) return res;

    // Otra petición ya renovó el token mientras esta estaba en vuelo.
    final current = auth.accessToken;
    if (current != null && current != used) return _once(method, path, json);

    if (await auth.refreshSession()) return _once(method, path, json);
    return res;
  }

  Future<http.Response> _once(String method, String path, Object? json) async {
    final request = http.Request(method, Uri.parse('$apiBase$path'));
    final token = auth.accessToken;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (json != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(json);
    }
    final streamed = await _client.send(request).timeout(_timeout);
    return http.Response.fromStream(streamed);
  }
}