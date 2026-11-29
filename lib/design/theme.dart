import 'package:flutter/foundation.dart' show ChangeNotifier, immutable;
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Lleva la paleta dentro del ThemeData.
@immutable
class LiquidMaterial extends ThemeExtension<LiquidMaterial> {
  const LiquidMaterial(this.palette);

  final LiquidPalette palette;

  @override
  LiquidMaterial copyWith({LiquidPalette? palette}) =>
      LiquidMaterial(palette ?? this.palette);

  @override
  LiquidMaterial lerp(ThemeExtension<LiquidMaterial>? other, double t) {
    if (other is! LiquidMaterial) return this;
    return LiquidMaterial(LiquidPalette.lerp(palette, other.palette, t));
  }
}

extension LiquidContext on BuildContext {
  /// Paleta del tema activo. Si la app no instaló [LiquidTheme], se elige
  /// según el brillo del tema, para que los componentes funcionen igual.
  LiquidPalette get liquid {
    final theme = Theme.of(this);
    return theme.extension<LiquidMaterial>()?.palette ??
        (theme.brightness == Brightness.dark
            ? LiquidPalette.dark
            : LiquidPalette.light);
  }
}

abstract final class LiquidTheme {
  static ThemeData light() => _build(LiquidPalette.light, Brightness.light);
  static ThemeData dark() => _build(LiquidPalette.dark, Brightness.dark);

  static ThemeData _build(LiquidPalette p, Brightness brightness) {
    // Monocromático también en el esquema: el error se distingue por icono
    // y texto, no por un color.
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.ink,
      onPrimary: p.onInk,
      secondary: p.inkMuted,
      onSecondary: p.onInk,
      error: p.ink,
      onError: p.onInk,
      surface: p.surface,
      onSurface: p.ink,
    );

    final base = ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: p.base,
      canvasColor: p.base,
      splashFactory: NoSplash.splashFactory,
      textTheme: LiquidTypography.textTheme(),
      extensions: [LiquidMaterial(p)],
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink),
    );
  }
}

/// Modo claro, oscuro o automático. Guardar la preferencia es cosa de la app.
class LiquidThemeController extends ChangeNotifier {
  LiquidThemeController([ThemeMode initial = ThemeMode.system]) : _mode = initial;

  ThemeMode _mode;

  ThemeMode get mode => _mode;

  set mode(ThemeMode value) {
    if (value == _mode) return;
    _mode = value;
    notifyListeners();
  }

  /// Alterna a partir del brillo que se está viendo realmente.
  void toggle(Brightness visible) =>
      mode = visible == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
}