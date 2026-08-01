import 'package:flutter/material.dart';

/// Catálogo central de las poses de Yachi.
///
/// Todas las ilustraciones son 1536x1024 (apaisadas, con la mascota centrada
/// y bastante espacio transparente alrededor). Por eso siempre se dibujan con
/// [BoxFit.contain] y se dimensionan por altura: el ancho sale solo.
///
/// Si agregas una pose nueva, ponla en `assets/mascot/` y añádela aquí; así
/// todo el equipo usa el mismo nombre en lugar de rutas sueltas por pantalla.
enum YachiPose {
  /// Saludando con la patita. Bienvenida y primer contacto.
  welcome('assets/mascot/mascot-welcome.png'),

  /// Señalando y presentando algo. Saludos de Inicio y explicaciones.
  explaining('assets/mascot/mascot-explaining.png'),

  /// Leyendo un libro sentado. Perfil y contextos de lectura.
  reading('assets/mascot/mascot-reading.png'),

  /// Pensativo con globo de "?". Estados vacíos y contenido por llegar.
  thinking('assets/mascot/mascot-thinking.png'),

  // --- En standby: listas para usar, todavía sin pantalla que las muestre ---

  /// Celebrando. Para recompensas al completar un nivel o mundo (Biblioteca).
  celebration('assets/mascot/mascot-celebration.png'),

  /// Festejando una respuesta acertada. Para el feedback `correct` de Gemma.
  correctAnswer('assets/mascot/mascot-correct-answer.png'),

  /// Animando a reintentar. Para el feedback `partial` o `incorrect` de Gemma.
  tryAgain('assets/mascot/mascot-try-again.png'),

  /// Confundido. Para errores de conexión con el edge o audio no entendido.
  confused('assets/mascot/mascot-confused.png');

  const YachiPose(this.asset);

  final String asset;
}

/// Muestra a Yachi en una pose concreta, dimensionado por [height].
///
/// El ancho queda libre (las ilustraciones son apaisadas), así que dentro de
/// un [Row] conviene envolverlo o darle un ancho máximo si el espacio es justo.
class YachiImage extends StatelessWidget {
  const YachiImage({
    super.key,
    required this.pose,
    required this.height,
    this.semanticLabel,
  });

  final YachiPose pose;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      pose.asset,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: semanticLabel ?? 'Yachi, la mascota de YachAI',
    );
  }
}
