const _reserved = {
  'me', 'admin', 'administrator', 'owner', 'root', 'system', 'support',
  'staff', 'mod', 'moderator', 'api', 'auth', 'users', 'user', 'settings',
  'login', 'logout', 'register', 'health', 'null', 'undefined', 'neiath',
  'passc',
};

final _control = RegExp(r'\p{Cc}', unicode: true);
final _newlines = RegExp(r'[\n\r]');

/// Campo de texto opcional: vacío es válido (borra el dato).
String? optionalText(String? v, int max, {bool multiline = false}) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return null;
  if (t.length > max) return 'Máximo $max caracteres';
  final probe = multiline ? t.replaceAll(_newlines, '') : t;
  if (_control.hasMatch(probe)) return 'Contiene caracteres no permitidos';
  return null;
}

String? validateBirthDate(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return null;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(t);
  if (m == null) return 'Usa el formato AAAA-MM-DD';
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final date = DateTime.utc(y, mo, d);
  if (date.year != y || date.month != mo || date.day != d) {
    return 'Fecha no válida';
  }
  if (date.isBefore(DateTime.utc(1900)) ||
      date.isAfter(DateTime.now().toUtc())) {
    return 'Fecha fuera de rango';
  }
  return null;
}

String normalizeUsername(String v) => v.trim().toLowerCase();
String normalizeUid(String v) => v.trim().toUpperCase();

String? validateUsername(String? v) {
  final t = normalizeUsername(v ?? '');
  if (!RegExp(r'^[a-z0-9_]{3,30}$').hasMatch(t)) {
    return 'Solo minúsculas, números y guion bajo (3 a 30 caracteres)';
  }
  return _reserved.contains(t) ? 'Nombre reservado' : null;
}

String? validateUid(String? v) {
  final t = normalizeUid(v ?? '');
  if (!RegExp(r'^[A-Z0-9]{4,16}$').hasMatch(t)) {
    return 'Solo mayúsculas y números (4 a 16 caracteres)';
  }
  return _reserved.contains(t.toLowerCase()) ? 'Nombre reservado' : null;
}

String? validateNewPassword(String? v, String current) {
  final p = v ?? '';
  if (p.length < 12 || p.length > 128) return 'Entre 12 y 128 caracteres';
  if (p == current) return 'Debe ser distinta de la actual';
  return null;
}