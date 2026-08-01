import 'package:flutter/material.dart';

/// Muestra el avatar ilustrado del perfil recortado en círculo.
///
/// [color] es el color de fondo de la ilustración (para que no haya
/// parpadeo mientras carga); [imageAsset] es la ilustración en sí.
///
/// El anillo de selección vive en un contenedor exterior aparte, con el
/// mismo grosor esté o no seleccionado (solo cambia de color a transparente).
/// Así el círculo de la imagen nunca se encoge ni cambia de tamaño al
/// seleccionar/deseleccionar.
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

  static const _ringWidth = 3.0;
  static const _ringGap = 3.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_ringGap),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent,
          width: _ringWidth,
        ),
      ),
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(color: Color(0x0D000000), blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Image.asset(imageAsset, fit: BoxFit.cover),
      ),
    );
  }
}
