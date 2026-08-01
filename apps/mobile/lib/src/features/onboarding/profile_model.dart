/// Local profile, matching the shape in `.local/contracts.md` (§7 Perfil local).
class Profile {
  const Profile({
    required this.profileId,
    required this.name,
    required this.avatarId,
    required this.createdAt,
  });

  final String profileId;
  final String name;
  final String avatarId;
  final DateTime createdAt;

  /// Devuelve una copia con el nombre y/o el avatar cambiados.
  /// `profileId` y `createdAt` son inmutables: identifican el perfil.
  Profile copyWith({String? name, String? avatarId}) => Profile(
        profileId: profileId,
        name: name ?? this.name,
        avatarId: avatarId ?? this.avatarId,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'profile_id': profileId,
        'name': name,
        'avatar_id': avatarId,
        'created_at': createdAt.toIso8601String(),
      };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        profileId: json['profile_id'] as String,
        name: json['name'] as String,
        avatarId: json['avatar_id'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
