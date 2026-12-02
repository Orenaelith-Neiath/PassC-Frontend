import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:http/browser_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'core/config.dart';
import 'features/auth/auth_controller.dart';
import 'router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // URLs limpias: /inicio, /<username>

  // withCredentials hace que el navegador envíe y reciba la cookie de refresh.
  final client = BrowserClient()..withCredentials = true;

  final auth = AuthController(apiBase: AppConfig.apiBase, client: client);
  await auth.restore(); // ¿hay sesión válida?


  final api = ApiClient(apiBase: AppConfig.apiBase, auth: auth, client: client);
  final loginHandler = HttpLoginHandler(
    Uri.parse('${AppConfig.apiBase}/auth/login'),
    client: client,
  );

  final themeController = PassCThemeController(); // día, noche o sistema

  final registerHandler = HttpRegisterHandler(
    Uri.parse('${AppConfig.apiBase}/auth/register'),
  );

  runApp(
    PassCApp(
      themeController: themeController,
      router: buildRouter(
        auth: auth,
        api: api,
        loginHandler: loginHandler,
        registerHandler: registerHandler, // nuevo
        themeController: themeController,
      ),
    ),
  );
}