import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

import '../../core/api_client.dart';
import '../auth/auth_controller.dart';
import 'profile_api.dart';
import 'profile_models.dart';
import 'widgets/identifier_editor.dart';
import 'widgets/password_card.dart';
import 'widgets/profile_card.dart';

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
  late final _profileApi = ProfileApi(widget.api);
  Profile? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await _profileApi.load();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result case ApiOk(:final value)) _profile = value;
    });
  }

  void _retry() {
    setState(() => _loading = true);
    _load();
  }

  void _onUsernameChanged(String username) {
    // El router redirige a /<nuevo username> al cambiar la sesión.
    widget.auth.updateUser({'username': username});
    _load();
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
                    child: _buildBody(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final profile = _profile;

    if (profile == null && _loading) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (profile == null) {
      final p = context.liquid;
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
                onPressed: _retry,
                child: const Text('Reintentar'),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileCard(profile: profile, api: _profileApi, onSaved: _load),
        const SizedBox(height: 28),
        IdentifiersCard(
          profile: profile,
          api: _profileApi,
          onUidChanged: _load,
          onUsernameChanged: _onUsernameChanged,
        ),
        const SizedBox(height: 28),
        PasswordCard(api: _profileApi),
      ],
    );
  }
}