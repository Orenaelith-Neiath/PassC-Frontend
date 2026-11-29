import 'package:material_ui/material_ui.dart';

import 'surface.dart';
import 'theme.dart';
import 'tokens.dart';

/// Botón que se hunde al presionarlo. [filled] lo hace del color de la tinta.
class LiquidButton extends StatefulWidget {
  const LiquidButton({
    required this.onPressed,
    required this.child,
    this.filled = false,
    this.loading = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool filled;
  final bool loading;

  @override
  State<LiquidButton> createState() => _LiquidButtonState();
}

class _LiquidButtonState extends State<LiquidButton> {
  bool _hover = false;
  bool _focus = false;
  bool _down = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  Widget build(BuildContext context) {
    final p = context.liquid;
    final fg = widget.filled ? p.onInk : p.ink;
    final depth = !_enabled
        ? LiquidDepth.disabled
        : _down
        ? LiquidDepth.pressed
        : _hover
        ? LiquidDepth.hover
        : LiquidDepth.rest;

    final label = DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: _enabled || widget.loading ? fg : fg.withValues(alpha: 0.5),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: fg),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [widget.child],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => setState(() => _down = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _down = false) : null,
          onTapCancel: _enabled ? () => setState(() => _down = false) : null,
          onTap: _enabled ? widget.onPressed : null,
          child: AnimatedScale(
            scale: _down ? 0.985 : 1,
            duration: LiquidMotion.of(context, LiquidMotion.press),
            curve: LiquidMotion.settle,
            child: LiquidSurface(
              depth: depth,
              radius: LiquidGeometry.radiusM,
              color: widget.filled ? p.ink : null,
              outlined: _focus,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // El texto se conserva para que el botón no cambie de ancho.
                  Opacity(opacity: widget.loading ? 0 : 1, child: label),
                  if (widget.loading)
                    SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}