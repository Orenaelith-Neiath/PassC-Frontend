import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../auth/auth_controller.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({required this.auth, required this.api, super.key});

  final AuthController auth;
  final ApiClient api;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const _fields = {
    'uid': 'UID',
    'username': 'Usuario',
    'realName': 'Nombre',
    'alias': 'Alias',
    'birthDate': 'Nacimiento',
    'gender': 'Género',
    'description': 'Descripción',
  };

  late Future<Map<String, Object?>> _profile = _load();

  Future<Map<String, Object?>> _load() async {
    final res = await widget.api.get('/users/me');
    if (res.statusCode != 200) throw StateError('HTTP ${res.statusCode}');
    return Map<String, Object?>.from(
      jsonDecode(utf8.decode(res.bodyBytes)) as Map,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil'),
        actions: [
          TextButton(
            onPressed: widget.auth.logout,
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, Object?>>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudo cargar el perfil'),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => setState(() => _profile = _load()),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          final data = snapshot.data!;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  for (final entry in _fields.entries)
                    ListTile(
                      title: Text(entry.value),
                      subtitle: Text('${data[entry.key] ?? '—'}'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}