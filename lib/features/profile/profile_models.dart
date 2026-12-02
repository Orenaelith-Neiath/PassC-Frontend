class Profile {
  const Profile({
    required this.uid,
    required this.username,
    this.realName,
    this.alias,
    this.birthDate,
    this.gender,
    this.description,
  });

  factory Profile.fromJson(Map<String, Object?> json) => Profile(
    uid: _text(json['uid']) ?? '',
    username: _text(json['username']) ?? '',
    realName: _text(json['realName']),
    alias: _text(json['alias']),
    birthDate: _date(json['birthDate']),
    gender: _text(json['gender']),
    description: _text(json['description']),
  );

  final String uid;
  final String username;
  final String? realName;
  final String? alias;
  final String? birthDate; // AAAA-MM-DD
  final String? gender; // MALE | FEMALE | NA
  final String? description;

  static String? _text(Object? v) => v is String && v.isNotEmpty ? v : null;

  // El backend puede devolver fecha ISO completa: se conserva solo AAAA-MM-DD.
  static String? _date(Object? v) =>
      v is String && v.length >= 10 ? v.substring(0, 10) : null;
}