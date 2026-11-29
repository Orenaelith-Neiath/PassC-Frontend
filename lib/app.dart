import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PassCApp extends StatelessWidget {
  const PassCApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PassC',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      routerConfig: router,
    );
  }
}