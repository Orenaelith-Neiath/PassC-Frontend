import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:passc_ui/passc_ui.dart';

enum AuthStatus { unknown, signedOut, signedIn }

/// Estado de sesión. El accessToken vive solo en memoria; el refresh token
/// va en la cookie httpOnly que gestiona el navegador.
class AuthController extends ChangeNotifier {
  AuthController({required this.apiBase, required this._client});

  final String apiBase;
  final http.Client _client;

  static const _json = {'Content-Type': 'application/json'};
  static const _timeout = Duration(seconds: 10);

  AuthStatus _status = AuthStatus.unknown;
  String? _accessToken;
  Map<String, Object?>? _user;
  Future<bool>? _refreshing;

  AuthStatus get status => _status;
  bool get isSignedIn => _status == AuthStatus.signedIn;
  String? get accessToken => _accessToken;
  Map<String, Object?>? get user => _user;

  /// Con sesión iniciada siempre hay username: sin él no se arma la ruta.
  String? get username {
    final value = _user?['username'];
    return value is String && value.isNotEmpty ? value : null;
  }

  /// Al abrir la app: pregunta al backend si hay una sesión válida.
  Future<void> restore() async {
    try {
      final res = await _client
          .post(Uri.parse('$apiBase/auth/refresh'), headers: _json, body: '{}')
          .timeout(_timeout);
      if (res.statusCode == 200) {
        await _applySession(jsonDecode(utf8.decode(res.bodyBytes)));
        return;
      }
    } catch (_) {
      // Sin red o respuesta inválida: se trata como sin sesión.
    }
    _clear();
  }

  /// Renueva el accessToken. Las llamadas simultáneas comparten una sola
  /// petición: el refresh token rota y reutilizar uno gastado cierra todas
  /// las sesiones. Devuelve true si hay un token nuevo.
  Future<bool> refreshSession() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    try {
      final res = await _client
          .post(Uri.parse('$apiBase/auth/refresh'), headers: _json, body: '{}')
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final body = jsonDecode(utf8.decode(res.bodyBytes));
        final token = body is Map ? body['accessToken'] : null;
        if (token is String && token.isNotEmpty) {
          _accessToken = token;
          return true;
        }
      } else if (res.statusCode == 401 || res.statusCode == 403) {
        _clear(); // la sesión ya no es válida
      }
    } catch (_) {
      // Red caída o respuesta inválida: se conserva la sesión actual.
    }
    return false;
  }

  Future<void> onLoginSuccess(LoginSuccess result) => _applySession(result.data);

  Future<void> logout() async {
    try {
      await _client
          .post(Uri.parse('$apiBase/auth/logout'), headers: _json, body: '{}')
          .timeout(_timeout);
    } catch (_) {
      // El logout local se hace igual.
    }
    _clear();
  }

  Future<void> _applySession(Object? decoded) async {
    final data = decoded is Map
        ? Map<String, Object?>.from(decoded)
        : const <String, Object?>{};
    final token = data['accessToken'];
    if (token is! String || token.isEmpty) {
      _clear();
      return;
    }

    final rawUser = data['user'];
    var user = rawUser is Map
        ? Map<String, Object?>.from(rawUser)
        : <String, Object?>{};

    // Si la respuesta no trae username, se obtiene de /auth/me.
    if (user['username'] is! String) {
      final me = await _fetchMe(token);
      if (me != null) user = {...user, ...me};
    }
    if (user['username'] is! String) {
      _clear(); // sin username no hay ruta de perfil
      return;
    }

    _accessToken = token;
    _user = user;
    _status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<Map<String, Object?>?> _fetchMe(String token) async {
    try {
      final res = await _client
          .get(
        Uri.parse('$apiBase/auth/me'),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final body = jsonDecode(utf8.decode(res.bodyBytes));
        if (body is Map) return Map<String, Object?>.from(body);
      }
    } catch (_) {
      // Se trata como sin datos.
    }
    return null;
  }

  void _clear() {
    _accessToken = null;
    _user = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }
  /// Actualiza datos del usuario en memoria (ej. tras cambiar el username).
  void updateUser(Map<String, Object?> changes) {
    final current = _user;
    if (current == null) return;
    _user = {...current, ...changes};
    notifyListeners();
  }
}
