import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

import '../../core/api_client.dart';
import '../auth/auth_controller.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    required this.auth,
    required this.api,
    required this.themeController,
    super.key,
  });

  final AuthController auth;
  final ApiClient api;
  final PassCThemeController themeController;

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
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 20,
                  runSpacing: 12,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PassCThemeSwitch(controller: widget.themeController),
                    LiquidButton(
                      onPressed: widget.auth.logout,
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  // Sin recorte, para que las sombras se vean enteras.
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.all(32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: FutureBuilder<Map<String, Object?>>(
                      future: _profile,
                      builder: _buildBody,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context,
      AsyncSnapshot<Map<String, Object?>> snapshot,
      ) {
    final theme = Theme.of(context);
    final p = context.liquid;

    if (snapshot.connectionState != ConnectionState.done) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (snapshot.hasError) {
      return LiquidSurface(
        radius: LiquidGeometry.radiusL,
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: p.ink),
                const SizedBox(width: 12),
                const Expanded(child: Text('No se pudo cargar el perfil')),
              ],
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.all(8),
              child: LiquidButton(
                onPressed: () => setState(() => _profile = _load()),
                child: const Text('Reintentar'),
              ),
            ),
          ],
        ),
      );
    }

    final data = snapshot.data!;
    final username = widget.auth.username;

    return LiquidSurface(
      radius: LiquidGeometry.radiusL,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Mi perfil', style: theme.textTheme.headlineSmall),
          if (username != null) ...[
            const SizedBox(height: 4),
            Text(
              '@$username',
              style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
            ),
          ],
          for (final entry in _fields.entries)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text('${data[entry.key] ?? '—'}', style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
        ],
      ),
    );
  }
}