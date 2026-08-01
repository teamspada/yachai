import 'package:flutter/material.dart';

/// Fondo 2.5D del mapa: cielo con gradiente, siluetas de montañas en dos
/// planos (la opacidad baja simula profundidad) y árboles dispersos.
class MapBackground extends StatelessWidget {
  const MapBackground({super.key, required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFBDE8F5),
            theme.scaffoldBackgroundColor,
          ],
        ),
      ),
      child: CustomPaint(
        painter: _SceneryPainter(primary: theme.colorScheme.primary),
        size: Size.infinite,
      ),
    );
  }
}

class _SceneryPainter extends CustomPainter {
  const _SceneryPainter({required this.primary});

  final Color primary;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Montañas lejanas (más tenues = más lejos).
    _mountains(canvas, w, h, baseY: 0.12, peak: 0.10, opacity: 0.15);
    _mountains(canvas, w, h, baseY: 0.16, peak: 0.08, opacity: 0.25,
        shift: 0.35);

    // Árboles dispersos a los costados del camino.
    final treeSpots = <(double, double, double)>[
      (0.08, 0.30, 1.0),
      (0.90, 0.24, 0.8),
      (0.12, 0.52, 0.9),
      (0.88, 0.60, 1.1),
      (0.06, 0.78, 0.8),
      (0.92, 0.86, 1.0),
    ];
    for (final (fx, fy, s) in treeSpots) {
      _tree(canvas, Offset(w * fx, h * fy), 26 * s);
    }
  }

  void _mountains(
    Canvas canvas,
    double w,
    double h, {
    required double baseY,
    required double peak,
    required double opacity,
    double shift = 0,
  }) {
    final paint = Paint()..color = primary.withValues(alpha: opacity);
    final base = h * baseY + h * peak;
    final path = Path()..moveTo(0, base);
    const peaks = 4;
    for (var i = 0; i < peaks; i++) {
      final x0 = w * (i / peaks + shift / peaks);
      final x1 = w * ((i + 1) / peaks + shift / peaks);
      path.lineTo((x0 + x1) / 2, h * baseY - h * peak * (i.isEven ? 1 : 0.6));
      path.lineTo(x1, base);
    }
    path
      ..lineTo(w, base)
      ..lineTo(w, 0)
      ..lineTo(-w, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _tree(Canvas canvas, Offset base, double s) {
    final trunk = Paint()..color = const Color(0xFF8D6E63);
    final crown = Paint()..color = primary.withValues(alpha: 0.7);
    canvas.drawRect(
      Rect.fromCenter(
        center: base.translate(0, -s * 0.3),
        width: s * 0.28,
        height: s * 0.7,
      ),
      trunk,
    );
    canvas.drawCircle(base.translate(0, -s), s * 0.75, crown);
  }

  @override
  bool shouldRepaint(_SceneryPainter oldDelegate) =>
      oldDelegate.primary != primary;
}
