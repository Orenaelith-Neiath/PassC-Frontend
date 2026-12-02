import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api_client.dart';
import 'profile_models.dart';

sealed class ApiResult<T> {
  const ApiResult();
}

final class ApiOk<T> extends ApiResult<T> {
  const ApiOk(this.value);
  final T value;
}

final class ApiFail<T> extends ApiResult<T> {
  const ApiFail(this.message);
  final String message;
}

/// Único punto que habla con las rutas de usuario. La UI no conoce rutas
/// ni códigos HTTP: solo recibe ApiOk o ApiFail con un mensaje listo.
class ProfileApi {
  const ProfileApi(this._api);

  final ApiClient _api;

  static const _editable = {
    'realName', 'alias', 'birthDate', 'gender', 'description',
  };

  Future<ApiResult<Profile>> load() => _call(
        () => _api.get('/users/me'),
        (res) => Profile.fromJson(
      Map<String, Object?>.from(_decode(res) as Map),
    ),
  );

  Future<ApiResult<void>> update(Map<String, Object?> changes) {
    // Lista blanca: nunca se envía un campo que no sea editable.
    final body = {
      for (final e in changes.entries)
        if (_editable.contains(e.key)) e.key: e.value,
    };
    return _call(() => _api.patch('/users/me', body), (_) {});
  }

  Future<ApiResult<void>> changeUsername(String username) => _call(
        () => _api.put('/users/me/username', {'username': username}),
        (_) {},
    messages: {409: 'Ese nombre de usuario ya está en uso'},
  );

  Future<ApiResult<void>> changeUid(String uid) => _call(
        () => _api.put('/users/me/uid', {'uid': uid}),
        (_) {},
    messages: {409: 'Ese UID ya está en uso'},
  );

  Future<ApiResult<void>> changePassword({
    required String current,
    required String next,
  }) =>
      _call(
            () => _api.put('/auth/password', {
          'currentPassword': current,
          'newPassword': next,
        }),
            (_) {},
        messages: {403: 'La contraseña actual es incorrecta'},
      );

  Future<ApiResult<T>> _call<T>(
      Future<http.Response> Function() send,
      T Function(http.Response res) onOk, {
        Map<int, String> messages = const {},
      }) async {
    final http.Response res;
    try {
      res = await send();
    } on TimeoutException {
      return ApiFail<T>('El servidor tardó demasiado en responder');
    } catch (_) {
      return ApiFail<T>('No se pudo conectar con el servidor');
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      try {
        return ApiOk<T>(onOk(res));
      } catch (_) {
        return ApiFail<T>('Respuesta inesperada del servidor');
      }
    }
    return ApiFail<T>(_messageFor(res, messages));
  }

  String _messageFor(http.Response res, Map<int, String> custom) {
    final status = res.statusCode;
    final body = _decode(res);

    // 400 de validación: { issues: [{ field, message }] }
    if (status == 400 && body is Map && body['issues'] is List) {
      final texts = {
        for (final i in body['issues'] as List)
          if (i is Map && i['message'] is String) i['message'] as String,
      };
      if (texts.isNotEmpty) return texts.join('. ');
    }

    return custom[status] ??
        switch (status) {
          400 => 'Datos no válidos',
          401 => 'Tu sesión expiró. Vuelve a iniciar sesión',
          403 => 'No tienes permiso para hacer esto',
          409 => 'Ese valor ya está en uso',
          429 => 'Demasiados intentos. Espera un momento e inténtalo de nuevo',
          >= 500 => 'El servidor tuvo un problema. Inténtalo más tarde',
          _ => 'No se pudo completar la operación',
        };
  }

  Object? _decode(http.Response res) {
    try {
      return jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      return null;
    }
  }
}