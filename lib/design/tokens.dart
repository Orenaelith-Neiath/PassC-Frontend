import 'package:flutter/foundation.dart' show immutable;
import 'package:material_ui/material_ui.dart';

// ── Colores ───────────────────────────────────────────────────────────────

/// Sistema cromático: estrictamente blanco, negro y grises.
@immutable
class LiquidPalette {
  const LiquidPalette({
    required this.base,
    required this.surface,
    required this.highlight,
    required this.shadow,
    required this.ink,
    required this.inkMuted,
    required this.onInk,
  });

  /// Fondo de la página.
  final Color base;

  /// Color del material.
  final Color surface;

  /// Luz ambiental: el lado iluminado del relieve.
  final Color highlight;

  /// Lado en sombra del relieve.
  final Color shadow;

  /// Tipografía e iconos.
  final Color ink;
  final Color inkMuted;

  /// Contenido sobre superficies rellenas de [ink].
  final Color onInk;

  static const light = LiquidPalette(
    base: Color(0xFFE6E6E6),
    surface: Color(0xFFEBEBEB),
    highlight: Color(0xFFFFFFFF),
    shadow: Color(0xFFB4B4B4),
    ink: Color(0xFF111111),
    inkMuted: Color(0xFF5A5A5A),
    onInk: Color(0xFFF2F2F2),
  );

  static const dark = LiquidPalette(
    base: Color(0xFF0C0C0C),
    surface: Color(0xFF131313),
    highlight: Color(0xFF2A2A2A),
    shadow: Color(0xFF000000),
    ink: Color(0xFFF2F2F2),
    inkMuted: Color(0xFFA0A0A0),
    onInk: Color(0xFF0C0C0C),
  );

  static LiquidPalette lerp(LiquidPalette a, LiquidPalette b, double t) {
    return LiquidPalette(
      base: Color.lerp(a.base, b.base, t)!,
      surface: Color.lerp(a.surface, b.surface, t)!,
      highlight: Color.lerp(a.highlight, b.highlight, t)!,
      shadow: Color.lerp(a.shadow, b.shadow, t)!,
      ink: Color.lerp(a.ink, b.ink, t)!,
      inkMuted: Color.lerp(a.inkMuted, b.inkMuted, t)!,
      onInk: Color.lerp(a.onInk, b.onInk, t)!,
    );
  }
}

// ── Geometría ─────────────────────────────────────────────────────────────

/// Geometría orgánica controlada: esquinas continuas, sin aristas agresivas.
abstract final class LiquidGeometry {
  static const double radiusS = 14;
  static const double radiusM = 22;
  static const double radiusL = 32;

  /// Superelipse: la curva se funde con el lado recto. Si tu versión de
  /// Flutter no la trae, cambia esta línea por RoundedRectangleBorder.
  static ShapeBorder shape(double radius) =>
      RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius));
}

// ── Tipografía ────────────────────────────────────────────────────────────

/// Tipografía ligera y legible. Los colores los pone el tema.
abstract final class LiquidTypography {
  static TextTheme textTheme() => const TextTheme(
    displayMedium: TextStyle(
      fontSize: 52,
      fontWeight: FontWeight.w300,
      letterSpacing: -1.2,
      height: 1.1,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.2,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    ),
    bodyLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w400, height: 1.5),
    bodyMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.45),
    labelLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    ),
  );
}

// ── Movimiento ────────────────────────────────────────────────────────────

/// Movimiento con función: responde a la interacción, no decora.
abstract final class LiquidMotion {
  static const press = Duration(milliseconds: 140);
  static const enter = Duration(milliseconds: 420);

  static const Curve settle = Curves.easeOutCubic;

  /// Respeta "reducir movimiento" del sistema.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

// ── Profundidad ───────────────────────────────────────────────────────────

/// Positivo = relieve, negativo = hundido, 0 = plano.
abstract final class LiquidDepth {
  /// Distancia base de la sombra, en píxeles.
  static const double distance = 6;

  static const double rest = 1;
  static const double hover = 1.15;
  static const double pressed = -1;
  static const double disabled = 0.3;
}