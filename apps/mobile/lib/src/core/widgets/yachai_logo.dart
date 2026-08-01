import 'package:flutter/material.dart';

/// Logo de YachAI.
///
/// El archivo es cuadrado y trae su propio fondo azul a sangre (estilo ícono
/// de app), así que siempre se recorta con esquinas redondeadas en lugar de
/// dibujarse plano sobre el fondo crema de la app.
class YachaiLogo extends StatelessWidget {
  const YachaiLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      // Misma proporción que un ícono de app: ~22% del lado.
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.asset(
        'assets/brand/logo-yachai.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'YachAI',
      ),
    );
  }
}
