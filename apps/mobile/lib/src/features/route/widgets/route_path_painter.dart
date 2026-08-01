import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Pinta el camino serpenteante que une los nodos de nivel, con dos trazos
/// (borde tierra + interior claro) y una sombra elíptica bajo cada nodo para
/// el efecto 2.5D.
class RoutePathPainter extends CustomPainter {
  const RoutePathPainter({required this.anchors});

  /// Centros de los nodos, en píxeles, ordenados del primero al último nivel.
  final List<Offset> anchors;

  @override
  void paint(Canvas canvas, Size size) {
    if (anchors.length < 2) {
      _shadows(canvas);
      return;
    }

    final path = Path()..moveTo(anchors.first.dx, anchors.first.dy);
    for (var i = 1; i < anchors.length; i++) {
      final from = anchors[i - 1];
      final to = anchors[i];
      final midY = (from.dy + to.dy) / 2;
      path.cubicTo(from.dx, midY, to.dx, midY, to.dx, to.dy);
    }

    final outer = Paint()
      ..color = const Color(0xFFB08968)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round;
    final inner = Paint()
      ..color = const Color(0xFFE6CCB2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, outer);
    canvas.drawPath(path, inner);
    _shadows(canvas);
  }

  void _shadows(Canvas canvas) {
    final shadow = Paint()..color = Colors.black.withValues(alpha: 0.15);
    for (final anchor in anchors) {
      canvas.drawOval(
        Rect.fromCenter(
          center: anchor.translate(0, 34),
          width: 64,
          height: 18,
        ),
        shadow,
      );
    }
  }

  @override
  bool shouldRepaint(RoutePathPainter oldDelegate) =>
      !listEquals(oldDelegate.anchors, anchors);
}
