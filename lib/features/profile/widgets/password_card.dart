import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

import '../profile_api.dart';
import '../profile_validators.dart';
import 'form_parts.dart';

class PasswordCard extends StatefulWidget {
  const PasswordCard({required this.api, super.key});

  final ProfileApi api;

  @override
  State<PasswordCard> createState() => _PasswordCardState();
}

class _PasswordCardState extends State<PasswordCard> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  String? _done;

  @override
  void dispose() {
    for (final c in [_current, _next, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
      _done = null;
    });

    // Las contraseñas no se recortan: se envían tal cual.
    final result = await widget.api.changePassword(
      current: _current.text,
      next: _next.text,
    );
    if (!mounted) return;

    switch (result) {
      case ApiOk():
        _current.clear();
        _next.clear();
        _confirm.clear();
        setState(() {
          _loading = false;
          _done = 'Contraseña actualizada. Se cerraron tus otras sesiones.';
        });
      case ApiFail(:final message):
        setState(() {
          _loading = false;
          _error = message;
        });
    }
  }

  Widget _field(
      TextEditingController c,
      String label,
      String hint,
      String? Function(String?) validator, {
        bool last = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: LiquidTextField(
        controller: c,
        label: label,
        enabled: !_loading,
        obscureText: _obscure,
        autofillHints: [hint],
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onFieldSubmitted: last ? (_) => _save() : null,
        validator: validator,
        suffix: IconButton(
          tooltip: _obscure ? 'Mostrar contraseña' : 'Ocultar contraseña',
          icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Contraseña',
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(_current, 'Contraseña actual', AutofillHints.password,
                      (v) => (v == null || v.isEmpty) ? 'Campo obligatorio' : null),
              _field(_next, 'Nueva contraseña', AutofillHints.newPassword,
                      (v) => validateNewPassword(v, _current.text)),
              _field(_confirm, 'Repite la nueva contraseña',
                  AutofillHints.newPassword,
                      (v) => v == _next.text ? null : 'No coinciden',
                  last: true),
              if (_error != null) FormMessage.error(_error!),
              if (_done != null) FormMessage.success(_done!),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: LiquidButton(
                    filled: true,
                    loading: _loading,
                    onPressed: _save,
                    child: const Text('Cambiar contraseña'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}