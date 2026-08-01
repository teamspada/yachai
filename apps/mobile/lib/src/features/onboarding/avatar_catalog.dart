import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Un avatar predefinido: animalito peruano ilustrado + color de marca.
///
/// `id` es un string estable (no depende del archivo ni del nombre del
/// animal), así que la ilustración se puede reemplazar sin romper perfiles
/// ya guardados.
class AvatarOption {
  const AvatarOption({
    required this.id,
    required this.imageAsset,
    required this.color,
    required this.label,
  });

  final String id;
  final String imageAsset;
  final Color color;

  /// Nombre legible, para mostrarlo en el perfil y para lectores de pantalla.
  final String label;
}

const avatarCatalog = <AvatarOption>[
  AvatarOption(
    id: 'yachi_blue',
    imageAsset: 'assets/avatares/avatar4.png',
    color: YachaiColors.primary,
    label: 'Llama turquesa',
  ),
  AvatarOption(
    id: 'yachi_coral',
    imageAsset: 'assets/avatares/avatar5.png',
    color: YachaiColors.secondary,
    label: 'Zorro andino',
  ),
  AvatarOption(
    id: 'yachi_yellow',
    imageAsset: 'assets/avatares/avatar1.png',
    color: YachaiColors.tertiary,
    label: 'Guacamayo dorado',
  ),
  AvatarOption(
    id: 'yachi_purple',
    imageAsset: 'assets/avatares/avatar2.png',
    color: YachaiColors.accent,
    label: 'Mono choro',
  ),
  AvatarOption(
    id: 'yachi_green',
    imageAsset: 'assets/avatares/avatar6.png',
    color: YachaiColors.success,
    label: 'Oso de anteojos',
  ),
  AvatarOption(
    id: 'yachi_red',
    imageAsset: 'assets/avatares/avatar3.png',
    color: YachaiColors.berry,
    label: 'Cóndor andino',
  ),
];

AvatarOption avatarById(String id) =>
    avatarCatalog.firstWhere((a) => a.id == id, orElse: () => avatarCatalog.first);
