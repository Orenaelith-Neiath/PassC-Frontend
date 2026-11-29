import 'dart:ui' show BlurStyle, MaskFilter, Path, PathOperation;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'tokens.dart';

/// Superficie de Soft Organic Liquid.
class LiquidSurface extends StatelessWidget {
  const LiquidSurface({
    required this.child,
    this.depth = LiquidDepth.rest,
    this.radius = LiquidGeometry.radiusM,
    this.color,
    this.padding = EdgeInsets.zero,
    this.outlined = false,
    super.key,
  });

  final Widget child;

  /// Ver [LiquidDepth]. Los cambios se animan.
  final double depth;
  final double radius;

  /// Color del material; por defecto el de la paleta.
  final Color? color;
  final EdgeInsetsGeometry padding;

  /// Contorno para foco y errores (no depende solo del relieve).
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final p = context.liquid;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: depth),
      duration: LiquidMotion.of(context, LiquidMotion.press),
      curve: LiquidMotion.settle,
      builder: (context, d, child) => CustomPaint(
        painter: _LiquidPainter(
          depth: d,
          shape: LiquidGeometry.shape(radius),
          base: color ?? p.surface,
          highlight: p.highlight,
          shadow: p.shadow,
          outline: outlined ? p.ink : null,
        ),
        child: Padding(padding: padding, child: child),
      ),
      child: child,
    );
  }
}

class _LiquidPainter extends CustomPainter {
  const _LiquidPainter({
    required this.depth,
    required this.shape,
    required this.base,
    required this.highlight,
    required this.shadow,
    this.outline,
  });

  final double depth;
  final ShapeBorder shape;
  final Color base;
  final Color highlight;
  final Color shadow;
  final Color? outline;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = shape.getOuterPath(rect);
    final raised = depth > 0 ? depth : 0.0;
    final sunken = depth < 0 ? -depth : 0.0;

    // Relieve: luz arriba a la izquierda, sombra abajo a la derecha.
    if (raised > 0.01) {
      final d = LiquidDepth.distance * raised;
      canvas.drawPath(path.shift(Offset(d, d)), _blur(shadow, d));
      canvas.drawPath(path.shift(Offset(-d, -d)), _blur(highlight, d));
    }

    // Volumen sutil y mate: convexo si está elevado, cóncavo si está hundido.
    final lit = Color.lerp(base, highlight, 0.22)!;
    final dim = Color.lerp(base, shadow, 0.14)!;
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: depth >= 0 ? [lit, dim] : [dim, lit],
        ).createShader(rect),
    );

    // Hundido: sombras interiores con la luz en el mismo sentido.
    if (sunken > 0.01) {
      final d = LiquidDepth.distance * sunken * 0.6;
      canvas.save();
      canvas.clipPath(path);
      final field = Path()..addRect(rect.inflate(d * 6));
      canvas.drawPath(
        Path.combine(PathOperation.difference, field, path.shift(Offset(d, d))),
        _blur(shadow, d),
      );
      canvas.drawPath(
        Path.combine(PathOperation.difference, field, path.shift(Offset(-d, -d))),
        _blur(highlight, d),
      );
      canvas.restore();
    }

    if (outline != null) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = outline!.withValues(alpha: 0.75),
      );
    }
  }

  Paint _blur(Color color, double sigma) => Paint()
    ..color = color
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

  @override
  bool shouldRepaint(_LiquidPainter old) =>
      old.depth != depth ||
          old.shape != shape ||
          old.base != base ||
          old.highlight != highlight ||
          old.shadow != shadow ||
          old.outline != outline;
}