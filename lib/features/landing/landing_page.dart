import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

import '../../design/components.dart';
import '../../design/surface.dart';
import '../../design/theme.dart';
import '../../design/tokens.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({
    required this.loginHandler,
    required this.onLoggedIn,
    super.key,
  });

  final LoginHandler loginHandler;
  final void Function(LoginSuccess result) onLoggedIn;

  void _openLogin(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            // Sin recorte y con margen, para que las sombras se vean enteras.
            clipBehavior: Clip.none,
            padding: const EdgeInsets.all(28),
            child: LiquidSurface(
              radius: LiquidGeometry.radiusL,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Iniciar sesión',
                    style: Theme.of(dialogContext).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  PassCLoginForm(
                    handler: loginHandler,
                    onSuccess: (result) {
                      Navigator.of(dialogContext).pop(); // cierra el diálogo primero
                      onLoggedIn(result);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.liquid;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          clipBehavior: Clip.none,
          padding: const EdgeInsets.all(48),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: LiquidMotion.of(context, LiquidMotion.enter),
              curve: LiquidMotion.settle,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 16),
                  child: child,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'PassC',
                    style: theme.textTheme.displayMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Un autenticador y gestor de usuarios: una sola cuenta para '
                        'tus servicios y un solo lugar para administrar tus datos '
                        'y tus sesiones.',
                    style: theme.textTheme.bodyLarge?.copyWith(color: p.inkMuted),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  const LiquidSurface(
                    radius: LiquidGeometry.radiusL,
                    padding: EdgeInsets.all(28),
                    child: Column(
                      children: [
                        _Feature(
                          icon: Icons.person_outline,
                          title: 'Una sola cuenta',
                          text: 'Un único acceso para todos tus servicios.',
                        ),
                        SizedBox(height: 24),
                        _Feature(
                          icon: Icons.tune,
                          title: 'Tus datos, en un solo lugar',
                          text: 'Consulta y edita tu perfil cuando quieras.',
                        ),
                        SizedBox(height: 24),
                        _Feature(
                          icon: Icons.devices_outlined,
                          title: 'Sesiones bajo control',
                          text: 'Revisa dónde has iniciado sesión y ciérralas.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      LiquidButton(
                        filled: true,
                        onPressed: () => _openLogin(context),
                        child: const Text('Iniciar sesión'),
                      ),
                      // Se activa cuando passc_ui incluya el registro.
                      const LiquidButton(
                        onPressed: null,
                        child: Text('Crear cuenta'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.liquid;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: p.ink),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}