import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A predefined, code-only avatar (color + emoji glyph). No art assets yet —
/// `id` is a stable string so a real illustration can replace the glyph
/// later without changing stored profiles or the data model.
class AvatarOption {
  const AvatarOption({
    required this.id,
    required this.emoji,
    required this.color,
    required this.label,
  });

  final String id;
  final String emoji;
  final Color color;

  /// Nombre legible, para mostrarlo en el perfil y para lectores de pantalla.
  final String label;
}

const avatarCatalog = <AvatarOption>[
  AvatarOption(
    id: 'yachi_blue',
    emoji: '🐹',
    color: YachaiColors.primary,
    label: 'Cuy turquesa',
  ),
  AvatarOption(
    id: 'yachi_coral',
    emoji: '🦊',
    color: YachaiColors.secondary,
    label: 'Zorro coral',
  ),
  AvatarOption(
    id: 'yachi_yellow',
    emoji: '🦉',
    color: YachaiColors.tertiary,
    label: 'Búho dorado',
  ),
  AvatarOption(
    id: 'yachi_purple',
    emoji: '🦋',
    color: YachaiColors.accent,
    label: 'Mariposa lila',
  ),
  AvatarOption(
    id: 'yachi_green',
    emoji: '🐢',
    color: YachaiColors.success,
    label: 'Tortuga verde',
  ),
];

AvatarOption avatarById(String id) =>
    avatarCatalog.firstWhere((a) => a.id == id, orElse: () => avatarCatalog.first);
