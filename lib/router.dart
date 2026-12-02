import 'package:go_router/go_router.dart';
import 'package:passc_ui/passc_ui.dart';

import 'core/api_client.dart';
import 'features/auth/auth_controller.dart';
import 'features/landing/landing_page.dart';
import 'features/profile/profile_page.dart';

GoRouter buildRouter({
  required AuthController auth,
  required ApiClient api,
  required LoginHandler loginHandler,
  required RegisterHandler registerHandler, // nuevo
  required PassCThemeController themeController,
}) {
  return GoRouter(
    initialLocation: '/inicio',
    refreshListenable: auth, // re-evalúa las redirecciones al cambiar la sesión
    redirect: (context, state) {
      final location = state.matchedLocation;

      if (!auth.isSignedIn) {
        return location == '/inicio' ? null : '/inicio';
      }

      // Con sesión, la única ruta válida es el perfil propio: /<username>.
      final home = '/${auth.username}';
      return location == home ? null : home;
    },
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/inicio'),
      // Las rutas fijas van antes que /:username.
      GoRoute(
        path: '/inicio',
        builder: (context, state) => LandingPage(
          loginHandler: loginHandler,
          registerHandler: registerHandler, // nuevo
          onLoggedIn: auth.onLoginSuccess,
          themeController: themeController,
        ),
      ),
      GoRoute(
        path: '/:username',
        builder: (context, state) => ProfilePage(
          auth: auth,
          api: api,
          themeController: themeController,
        ),
      ),
    ],
  );
}