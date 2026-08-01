import 'package:flutter/material.dart';

/// Muestra el avatar ilustrado del perfil recortado en círculo.
///
/// [color] es el color de fondo de la ilustración (para que no haya
/// parpadeo mientras carga); [imageAsset] es la ilustración en sí.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.color,
    required this.imageAsset,
    this.size = 48,
    this.selected = false,
  });

  final Color color;
  final String imageAsset;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: selected
            ? Border.all(color: Theme.of(context).colorScheme.primary, width: 3)
            : null,
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Image.asset(imageAsset, fit: BoxFit.cover),
    );
  }
}
