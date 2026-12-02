import 'package:material_ui/material_ui.dart';
import 'package:passc_ui/passc_ui.dart';

import '../profile_api.dart';
import '../profile_models.dart';
import '../profile_validators.dart';
import 'form_parts.dart';

class IdentifiersCard extends StatelessWidget {
  const IdentifiersCard({
    required this.profile,
    required this.api,
    required this.onUidChanged,
    required this.onUsernameChanged,
    super.key,
  });

  final Profile profile;
  final ProfileApi api;
  final VoidCallback onUidChanged;
  final ValueChanged<String> onUsernameChanged;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Identificadores',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IdentifierEditor(
            label: 'UID',
            value: profile.uid,
            normalize: normalizeUid,
            validate: validateUid,
            submit: api.changeUid,
            onChanged: (_) => onUidChanged(),
          ),
          IdentifierEditor(
            label: 'Usuario',
            value: profile.username,
            display: '@${profile.username}',
            normalize: normalizeUsername,
            validate: validateUsername,
            submit: api.changeUsername,
            onChanged: onUsernameChanged,
          ),
        ],
      ),
    );
  }
}

class IdentifierEditor extends StatefulWidget {
  const IdentifierEditor({
    required this.label,
    required this.value,
    required this.normalize,
    required this.validate,
    required this.submit,
    required this.onChanged,
    this.display,
    super.key,
  });

  final String label;
  final String value;
  final String? display;
  final String Function(String) normalize;
  final String? Function(String?) validate;
  final Future<ApiResult<void>> Function(String) submit;
  final ValueChanged<String> onChanged;

  @override
  State<IdentifierEditor> createState() => _IdentifierEditorState();
}

class _IdentifierEditorState extends State<IdentifierEditor> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _editing = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    _controller.text = widget.value;
    setState(() {
      _error = null;
      _editing = true;
    });
  }

  Future<void> _save() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    final value = widget.normalize(_controller.text);
    if (value == widget.value) {
      setState(() => _editing = false);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.submit(value);
    if (!mounted) return;

    switch (result) {
      case ApiOk():
      // setState antes de avisar: onChanged puede reemplazar esta página.
        setState(() {
          _loading = false;
          _editing = false;
        });
        widget.onChanged(value);
      case ApiFail(:final message):
        setState(() {
          _loading = false;
          _error = message;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_editing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldRow(widget.label, widget.display ?? widget.value),
          LeadingButton(label: 'Cambiar', onPressed: _start),
        ],
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          LiquidTextField(
            controller: _controller,
            label: widget.label,
            enabled: !_loading,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _save(),
            validator: widget.validate,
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