import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A predefined, code-only avatar (color + emoji glyph). No art assets yet —
/// `id` is a stable string so a real illustration can replace the glyph
/// later without changing stored profiles or the data model.
class AvatarOption {
  const AvatarOption({required this.id, required this.emoji, required this.color});

  final String id;
  final String emoji;
  final Color color;
}

const avatarCatalog = <AvatarOption>[
  AvatarOption(id: 'yachi_blue', emoji: '🐹', color: YachaiColors.primary),
  AvatarOption(id: 'yachi_coral', emoji: '🦊', color: YachaiColors.secondary),
  AvatarOption(id: 'yachi_yellow', emoji: '🦉', color: YachaiColors.tertiary),
  AvatarOption(id: 'yachi_purple', emoji: '🦋', color: YachaiColors.accent),
  AvatarOption(id: 'yachi_green', emoji: '🐢', color: YachaiColors.success),
];

AvatarOption avatarById(String id) =>
    avatarCatalog.firstWhere((a) => a.id == id, orElse: () => avatarCatalog.first);
