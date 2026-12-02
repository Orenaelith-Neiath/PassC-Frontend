import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

import '../profile_api.dart';
import '../profile_models.dart';
import '../profile_validators.dart';
import 'form_parts.dart';

class ProfileCard extends StatefulWidget {
  const ProfileCard({
    required this.profile,
    required this.api,
    required this.onSaved,
    super.key,
  });

  final Profile profile;
  final ProfileApi api;
  final VoidCallback onSaved;

  @override
  State<ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<ProfileCard> {
  static const _genders = {
    'MALE': 'Hombre',
    'FEMALE': 'Mujer',
    'NA': 'Prefiero no decirlo',
  };

  final _formKey = GlobalKey<FormState>();
  final _realName = TextEditingController();
  final _alias = TextEditingController();
  final _birthDate = TextEditingController();
  final _description = TextEditingController();
  String? _gender;
  bool _editing = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_realName, _alias, _birthDate, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  void _startEditing() {
    final p = widget.profile;
    _realName.text = p.realName ?? '';
    _alias.text = p.alias ?? '';
    _birthDate.text = p.birthDate ?? '';
    _description.text = p.description ?? '';
    setState(() {
      _gender = p.gender;
      _error = null;
      _editing = true;
    });
  }

  String? _clean(TextEditingController c) {
    final t = c.text.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _save() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    final p = widget.profile;

    // Solo se envía lo que cambió; null borra el campo.
    final changes = <String, Object?>{
      if (_clean(_realName) != p.realName) 'realName': _clean(_realName),
      if (_clean(_alias) != p.alias) 'alias': _clean(_alias),
      if (_clean(_birthDate) != p.birthDate) 'birthDate': _clean(_birthDate),
      if (_gender != p.gender) 'gender': _gender,
      if (_clean(_description) != p.description)
        'description': _clean(_description),
    };
    if (changes.isEmpty) {
      setState(() => _editing = false);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.api.update(changes);
    if (!mounted) return;

    switch (result) {
      case ApiOk():
        setState(() {
          _loading = false;
          _editing = false;
        });
        widget.onSaved();
      case ApiFail(:final message):
        setState(() {
          _loading = false;
          _error = message;
        });
    }
  }

  @override
  Widget build(BuildContext context) => SectionCard(
    title: 'Mi perfil',
    child: _editing ? _buildForm(context) : _buildView(),
  );

  Widget _buildView() {
    final p = widget.profile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldRow('Nombre', p.realName),
        FieldRow('Alias', p.alias),
        FieldRow('Nacimiento', p.birthDate),
        FieldRow('Género', _genders[p.gender]),
        FieldRow('Descripción', p.description),
        LeadingButton(label: 'Editar', onPressed: _startEditing),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: context.liquid.inkMuted,
    );
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          LiquidTextField(
            controller: _realName,
            label: 'Nombre',
            enabled: !_loading,
            textInputAction: TextInputAction.next,
            validator: (v) => optionalText(v, 100),
          ),
          const SizedBox(height: 20),
          LiquidTextField(
            controller: _alias,
            label: 'Alias',
            enabled: !_loading,
            textInputAction: TextInputAction.next,
            validator: (v) => optionalText(v, 50),
          ),
          const SizedBox(height: 20),
          LiquidTextField(
            controller: _birthDate,
            label: 'Nacimiento (AAAA-MM-DD)',
            enabled: !_loading,
            keyboardType: TextInputType.datetime,
            textInputAction: TextInputAction.next,
            validator: validateBirthDate,
          ),
          const SizedBox(height: 20),
          Text('Género', style: muted),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final e in _genders.entries)
                  Semantics(
                    selected: _gender == e.key,
                    child: LiquidButton(
                      filled: _gender == e.key,
                      // Tocar el seleccionado lo deselecciona (borra el dato).
                      onPressed: _loading
                          ? null
                          : () => setState(
                            () => _gender = _gender == e.key ? null : e.key,
                      ),
                      child: Text(e.value),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LiquidTextField(
            controller: _description,
            label: 'Descripción',
            enabled: !_loading,
            minLines: 3,
            maxLines: 8,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            validator: (v) => optionalText(v, 500, multiline: true),
          ),
          if (_error != null) FormMessage.error(_error!),
          FormActions(
            loading: _loading,
            onSave: _save,
            onCancel: () => setState(() => _editing = false),
          ),
        ],
      ),
    );
  }
}