import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:passc_frontend/core/api_client.dart';
import 'package:passc_frontend/features/auth/auth_controller.dart';

const _base = 'https://api.example.com';

Future<(AuthController, ApiClient)> _setup(MockClientHandler fn) async {
  final client = MockClient(fn);
  final auth = AuthController(apiBase: _base, client: client);
  await auth.restore();
  return (auth, ApiClient(apiBase: _base, auth: auth, client: client));
}

void main() {
  test('añade el token Bearer a la petición', () async {
    String? sent;
    final (_, api) = await _setup((req) async {
      if (req.url.path == '/auth/refresh') {
        return http.Response(
          '{"accessToken":"abc","user":{"username":"ana"}}',
          200,
        );
      }
      sent = req.headers['Authorization'];
      return http.Response('{}', 200);
    });

    final res = await api.get('/users/me');

    expect(res.statusCode, 200);
    expect(sent, 'Bearer abc');
  });

  test('varias peticiones con 401 comparten un solo refresh', () async {
    var refreshCalls = 0;
    final (_, api) = await _setup((req) async {
      switch (req.url.path) {
        case '/auth/refresh':
          refreshCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          final token = refreshCalls == 1 ? 'old' : 'new';
          return http.Response(
            '{"accessToken":"$token","user":{"username":"ana"}}',
            200,
          );
        case '/users/me':
          return req.headers['Authorization'] == 'Bearer new'
              ? http.Response('{"uid":"A1B2"}', 200)
              : http.Response('{"error":"No autorizado"}', 401);
      }
      return http.Response('', 404);
    });

    final results = await Future.wait([
      api.get('/users/me'),
      api.get('/users/me'),
      api.get('/users/me'),
    ]);

    expect(results.map((r) => r.statusCode), everyElement(200));
    expect(refreshCalls, 2); // 1 al restaurar + 1 compartido
  });

  test('si el refresh es rechazado, devuelve el 401 y cierra la sesión', () async {
    var refreshCalls = 0;
    final (auth, api) = await _setup((req) async {
      if (req.url.path == '/auth/refresh') {
        refreshCalls++;
        return refreshCalls == 1
            ? http.Response(
          '{"accessToken":"old","user":{"username":"ana"}}',
          200,
        )
            : http.Response('{"error":"No autorizado"}', 401);
      }
      return http.Response('{"error":"No autorizado"}', 401);
    });
    expect(auth.isSignedIn, isTrue);

    final res = await api.get('/users/me');

    expect(res.statusCode, 401);
    expect(auth.status, AuthStatus.signedOut);
  });

  test('si el refresh falla por red, conserva la sesión', () async {
    var refreshCalls = 0;
    final (auth, api) = await _setup((req) async {
      if (req.url.path == '/auth/refresh') {
        refreshCalls++;
        if (refreshCalls == 1) {
          return http.Response(
            '{"accessToken":"old","user":{"username":"ana"}}',
            200,
          );
        }
        throw http.ClientException('sin red');
      }
      return http.Response('{"error":"No autorizado"}', 401);
    });

    final res = await api.get('/users/me');

    expect(res.statusCode, 401);
    expect(auth.isSignedIn, isTrue);
  });
}