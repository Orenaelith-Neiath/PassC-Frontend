import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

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
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: PassCLoginForm(
                handler: loginHandler,
                onSuccess: (result) {
                  Navigator.of(dialogContext).pop(); // cierra el diálogo primero
                  onLoggedIn(result);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('PassC', style: text.displayMedium),
                const SizedBox(height: 16),
                Text(
                  'Un autenticador y gestor de usuarios: una sola cuenta para '
                      'tus servicios y un solo lugar para administrar tus datos '
                      'y tus sesiones.',
                  style: text.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton(
                      onPressed: () => _openLogin(context),
                      child: const Text('Iniciar sesión'),
                    ),
                    // Se activa cuando passc_ui incluya el registro (v0.2.0).
                    const OutlinedButton(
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
    );
  }
}