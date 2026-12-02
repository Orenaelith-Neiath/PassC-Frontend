import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({
    required this.loginHandler,
    required this.registerHandler,
    required this.onLoggedIn,
    required this.themeController,
    super.key,
  });

  final LoginHandler loginHandler;
  final RegisterHandler registerHandler;
  final void Function(LoginSuccess result) onLoggedIn;
  final PassCThemeController themeController;

  Future<void> _showCard(
      BuildContext context, {
        required String title,
        required Widget Function(BuildContext dialogContext) form,
      }) {
    return showDialog<void>(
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
                    title,
                    style: Theme.of(dialogContext).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  form(dialogContext),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openLogin(BuildContext context) => _showCard(
    context,
    title: 'Iniciar sesión',
    form: (dialogContext) => PassCLoginForm(
      handler: loginHandler,
      onSuccess: (result) {
        Navigator.of(dialogContext).pop(); // cierra el diálogo primero
        onLoggedIn(result);
      },
    ),
  );

  void _openRegister(BuildContext context) => _showCard(
    context,
    title: 'Crear cuenta',
    form: (dialogContext) => PassCRegisterForm(
      handler: registerHandler,
      onSuccess: (_) {
        Navigator.of(dialogContext).pop();
        _openLogin(context); // el registro no inicia sesión solo
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.liquid;
    final narrow = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                clipBehavior: Clip.none,
                padding: const EdgeInsets.fromLTRB(32, 80, 32, 48),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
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
                          'NEIATH',
                          style: theme.textTheme.labelLarge?.copyWith(
                            letterSpacing: 4,
                            color: p.inkMuted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Bienvenido al ecosistema de software Neiath',
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontSize: narrow ? 34 : 44,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'PassC es tu cuenta única para todo el software de '
                              'Neiath. Desde aquí inicias sesión y administras tu '
                              'perfil, tus datos y tus sesiones.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: p.inkMuted,
                          ),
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
                                text: 'Un único acceso para todos los servicios '
                                    'del ecosistema.',
                              ),
                              SizedBox(height: 24),
                              _Feature(
                                icon: Icons.tune,
                                title: 'Tu perfil, en un solo lugar',
                                text: 'Consulta y gestiona tus datos cuando '
                                    'quieras.',
                              ),
                              SizedBox(height: 24),
                              _Feature(
                                icon: Icons.devices_outlined,
                                title: 'Sesiones bajo control',
                                text: 'Revisa dónde has iniciado sesión y '
                                    'ciérralas.',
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
                            LiquidButton(
                              onPressed: () => _openRegister(context),
                              child: const Text('Crear cuenta'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 24,
              child: PassCThemeSwitch(controller: themeController),
            ),
          ],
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