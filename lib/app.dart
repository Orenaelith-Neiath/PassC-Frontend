import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'design/theme.dart';

class PassCApp extends StatelessWidget {
  const PassCApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PassC',
      theme: LiquidTheme.light(),
      darkTheme: LiquidTheme.dark(),
      themeMode: ThemeMode.system, // sigue al sistema; el interruptor llega con el menú
      routerConfig: router,
    );
  }
}