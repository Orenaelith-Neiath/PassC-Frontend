import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

/// Tarjeta con título; todas las secciones del perfil usan la misma.
class SectionCard extends StatelessWidget {
  const SectionCard({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LiquidSurface(
      radius: LiquidGeometry.radiusL,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          child,
        ],
      ),
    );
  }
}

/// Etiqueta + valor de solo lectura.
class FieldRow extends StatelessWidget {
  const FieldRow(this.label, this.value, {super.key});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.liquid;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted)),
          const SizedBox(height: 2),
          Text(value ?? '—', style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

/// Mensaje de error o éxito: icono + texto, no depende solo del color.
class FormMessage extends StatelessWidget {
  const FormMessage.error(this.text, {super.key}) : isError = true;
  const FormMessage.success(this.text, {super.key}) : isError = false;

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color =
    isError ? Theme.of(context).colorScheme.error : context.liquid.ink;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
                size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: TextStyle(color: color))),
          ],
        ),
      ),
    );
  }
}

/// Botón principal alineado a la izquierda (no se estira al ancho).
class LeadingButton extends StatelessWidget {
  const LeadingButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Margen para que el relieve no quede recortado.
      padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: LiquidButton(onPressed: onPressed, child: Text(label)),
      ),
    );
  }
}

/// Guardar / Cancelar de los formularios.
class FormActions extends StatelessWidget {
  const FormActions({
    required this.onSave,
    required this.onCancel,
    required this.loading,
    super.key,
  });

  final VoidCallback onSave;
  final VoidCallback onCancel;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          LiquidButton(
            filled: true,
            loading: loading,
            onPressed: onSave,
            child: const Text('Guardar'),
          ),
          LiquidButton(
            onPressed: loading ? null : onCancel,
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }
}