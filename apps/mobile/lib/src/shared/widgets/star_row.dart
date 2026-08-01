import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Fila de estrellas ganadas/totales (p. ej. ★★☆).
class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.earned,
    required this.total,
    this.size = 18,
  });

  final int earned;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Icon(
            i < earned ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i < earned ? YachaiColors.tertiary : Colors.black26,
          ),
      ],
    );
  }
}
