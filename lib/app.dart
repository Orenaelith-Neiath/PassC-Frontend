import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

class PassCApp extends StatelessWidget {
  const PassCApp({
    required this.router,
    required this.themeController,
    super.key,
  });

  final GoRouter router;
  final PassCThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return PassCThemeScope(
      controller: themeController,
      builder: (context, light, dark, mode) => MaterialApp.router(
        title: 'PassC',
        theme: light,
        darkTheme: dark,
        themeMode: mode, // automático por defecto; el interruptor lo cambia
        routerConfig: router,
      ),
    );
  }
}