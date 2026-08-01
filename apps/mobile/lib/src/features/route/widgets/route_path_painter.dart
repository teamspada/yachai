import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Pinta el camino serpenteante que une los nodos de nivel con volumen 2.5D:
/// sombra proyectada sobre el terreno, una "pared" inferior que da grosor,
/// la superficie de tierra en dos tonos y huellas a lo largo del centro.
class RoutePathPainter extends CustomPainter {
  const RoutePathPainter({required this.anchors});

  /// Centros de los nodos, en píxeles, ordenados del primero al último nivel.
  final List<Offset> anchors;

  static const double _thickness = 8; // grosor extruido del camino

  @override
  void paint(Canvas canvas, Size size) {
    if (anchors.length < 2) {
      _nodeShadows(canvas);
      return;
    }

    final path = Path()..moveTo(anchors.first.dx, anchors.first.dy);
    for (var i = 1; i < anchors.length; i++) {
      final from = anchors[i - 1];
      final to = anchors[i];
      final midY = (from.dy + to.dy) / 2;
      path.cubicTo(from.dx, midY, to.dx, midY, to.dx, to.dy);
    }

    // Sombra proyectada en el suelo.
    final castShadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(path.shift(const Offset(4, 12)), castShadow);

    // Pared lateral: mismo trazo desplazado hacia abajo, en tierra oscura.
    final wall = Paint()
      ..color = const Color(0xFF7A5C42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path.shift(const Offset(0, _thickness)), wall);

    // Superficie: borde de tierra + interior claro.
    final rim = Paint()
      ..color = const Color(0xFFB08968)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round;
    final surface = Paint()
      ..color = const Color(0xFFE6CCB2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, rim);
    canvas.drawPath(path, surface);

    _footprints(canvas, path);
    _nodeShadows(canvas);
  }

  /// Huellas (guiones cortos) a lo largo del centro del camino.
  void _footprints(Canvas canvas, Path path) {
    final paint = Paint()
      ..color = const Color(0xFFB08968).withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      // Se saltan los extremos para no pisar los nodos.
      for (var d = 48.0; d < metric.length - 48; d += 34) {
        canvas.drawPath(metric.extractPath(d, d + 10), paint);
      }
    }
  }

  /// Sombra elíptica de contacto bajo cada nodo.
  void _nodeShadows(Canvas canvas) {
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    for (final anchor in anchors) {
      canvas.drawOval(
        Rect.fromCenter(center: anchor.translate(2, 38), width: 66, height: 18),
        shadow,
      );
    }
  }

  @override
  bool shouldRepaint(RoutePathPainter oldDelegate) =>
      !listEquals(oldDelegate.anchors, anchors);
}
