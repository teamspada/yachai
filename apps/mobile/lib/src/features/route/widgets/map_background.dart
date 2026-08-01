import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Fondo 2.5D del mapa del bosque: cielo con gradiente, sol con halo,
/// montañas nevadas en dos planos, terreno con lomas suaves, árboles
/// frondosos, arbustos, pasto y luciérnagas que parpadean (¡bosque mágico!).
class MapBackground extends StatefulWidget {
  const MapBackground({super.key, required this.theme});

  final ThemeData theme;

  @override
  State<MapBackground> createState() => _MapBackgroundState();
}

class _MapBackgroundState extends State<MapBackground>
    with SingleTickerProviderStateMixin {
  // Ciclo lento compartido por luciérnagas y destellos.
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat();

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFBDE8F5),
            widget.theme.scaffoldBackgroundColor,
          ],
        ),
      ),
      child: CustomPaint(
        painter: _SceneryPainter(
          primary: widget.theme.colorScheme.primary,
          glow: _glow,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _SceneryPainter extends CustomPainter {
  _SceneryPainter({required this.primary, required this.glow})
    : super(repaint: glow);

  final Color primary;
  final Animation<double> glow;

  // Posiciones fraccionales (x, y, escala) — deterministas, a los costados
  // del camino (que zigzaguea entre 0.30 y 0.70 del ancho).
  static const _trees = <(double, double, double)>[
    (0.08, 0.30, 1.0),
    (0.90, 0.24, 0.85),
    (0.15, 0.40, 0.7),
    (0.85, 0.36, 0.65),
    (0.10, 0.52, 0.95),
    (0.88, 0.60, 1.1),
    (0.17, 0.66, 0.7),
    (0.83, 0.76, 0.8),
    (0.06, 0.78, 0.85),
    (0.92, 0.86, 1.0),
    (0.12, 0.93, 0.75),
    (0.94, 0.97, 0.7),
  ];

  static const _bushes = <(double, double, double)>[
    (0.22, 0.34, 1.0),
    (0.78, 0.29, 0.8),
    (0.05, 0.44, 0.7),
    (0.94, 0.48, 0.85),
    (0.20, 0.58, 0.9),
    (0.80, 0.67, 1.0),
    (0.24, 0.83, 0.8),
    (0.76, 0.90, 0.9),
  ];

  static const _grass = <(double, double)>[
    (0.13, 0.35),
    (0.82, 0.31),
    (0.26, 0.45),
    (0.70, 0.50),
    (0.09, 0.60),
    (0.90, 0.55),
    (0.30, 0.71),
    (0.74, 0.80),
    (0.18, 0.87),
    (0.60, 0.94),
    (0.40, 0.58),
    (0.86, 0.72),
  ];

  // (x, y, fase del parpadeo)
  static const _fireflies = <(double, double, double)>[
    (0.30, 0.27, 0.00),
    (0.68, 0.33, 0.13),
    (0.24, 0.47, 0.29),
    (0.62, 0.55, 0.41),
    (0.42, 0.64, 0.55),
    (0.76, 0.73, 0.63),
    (0.34, 0.81, 0.74),
    (0.55, 0.44, 0.82),
    (0.14, 0.71, 0.90),
    (0.86, 0.52, 0.37),
    (0.48, 0.90, 0.20),
  ];

  static const _sparkles = <(double, double, double)>[
    (0.20, 0.31, 0.50),
    (0.80, 0.42, 0.10),
    (0.28, 0.62, 0.80),
    (0.72, 0.58, 0.33),
    (0.16, 0.84, 0.66),
    (0.84, 0.92, 0.95),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _sun(canvas, Offset(w * 0.82, h * 0.055), 26);

    // Plano lejano: pálido, mezclado con el cielo (perspectiva atmosférica).
    _mountains(
      canvas,
      w,
      h,
      baseY: 0.13,
      peak: 0.10,
      top: Color.lerp(primary, Colors.white, 0.70)!,
      bottom: Color.lerp(primary, Colors.white, 0.85)!,
      snow: false,
    );
    // Plano cercano: más saturado, con cumbres nevadas.
    _mountains(
      canvas,
      w,
      h,
      baseY: 0.17,
      peak: 0.09,
      top: Color.lerp(primary, Colors.white, 0.35)!,
      bottom: Color.lerp(primary, Colors.white, 0.60)!,
      snow: true,
      shift: 0.35,
    );

    _ground(canvas, w, h);

    for (final (fx, fy) in _grass) {
      _grassTuft(canvas, Offset(w * fx, h * fy), 9);
    }
    for (final (fx, fy, s) in _bushes) {
      _bush(canvas, Offset(w * fx, h * fy), 16 * s);
    }
    for (final (fx, fy, s) in _trees) {
      _tree(canvas, Offset(w * fx, h * fy), 26 * s);
    }

    final t = glow.value;
    for (final (fx, fy, phase) in _fireflies) {
      _firefly(canvas, Offset(w * fx, h * fy), t, phase);
    }
    for (final (fx, fy, phase) in _sparkles) {
      _sparkle(canvas, Offset(w * fx, h * fy), t, phase);
    }
  }

  void _sun(Canvas canvas, Offset center, double r) {
    for (final (mult, alpha) in [(2.6, 0.10), (1.9, 0.16), (1.4, 0.25)]) {
      canvas.drawCircle(
        center,
        r * mult,
        Paint()..color = const Color(0xFFFFC300).withValues(alpha: alpha),
      );
    }
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFFFE082), Color(0xFFFFC300)],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
  }

  void _mountains(
    Canvas canvas,
    double w,
    double h, {
    required double baseY,
    required double peak,
    required Color top,
    required Color bottom,
    required bool snow,
    double shift = 0,
  }) {
    final base = h * baseY + h * peak;
    final path = Path()..moveTo(0, base);
    final peaks = <Offset>[];
    const count = 4;
    for (var i = 0; i < count; i++) {
      final x0 = w * (i / count + shift / count);
      final x1 = w * ((i + 1) / count + shift / count);
      final summit = Offset(
        (x0 + x1) / 2,
        h * baseY - h * peak * (i.isEven ? 1 : 0.6),
      );
      peaks.add(summit);
      path
        ..lineTo(summit.dx, summit.dy)
        ..lineTo(x1, base);
    }
    // Cerrar por la base: el relleno es el cuerpo de la montaña,
    // no el cielo por encima.
    path
      ..lineTo(w, base)
      ..close();

    final bounds = Rect.fromLTRB(0, h * baseY - h * peak, w, base);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(bounds),
    );

    if (!snow) return;
    // Cumbres nevadas: un pico blanco corto sobre cada cima.
    final snowPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (final summit in peaks) {
      final capW = w * 0.035;
      final capH = h * peak * 0.34;
      final cap = Path()
        ..moveTo(summit.dx, summit.dy)
        ..lineTo(summit.dx - capW, summit.dy + capH)
        ..lineTo(summit.dx - capW * 0.4, summit.dy + capH * 0.75)
        ..lineTo(summit.dx, summit.dy + capH * 1.05)
        ..lineTo(summit.dx + capW * 0.4, summit.dy + capH * 0.7)
        ..lineTo(summit.dx + capW, summit.dy + capH)
        ..close();
      canvas.drawPath(cap, snowPaint);
    }
  }

  /// Lomas suaves: elipses anchas en dos tonos que ondulan el terreno,
  /// cada una con una cresta iluminada hacia el sol.
  void _ground(Canvas canvas, double w, double h) {
    // Piso continuo de pasto desde la base de las montañas (0.26 h):
    // sin esto, el gradiente del cielo tiñe el terreno de azul.
    final groundTop = h * 0.26;
    canvas.drawRect(
      Rect.fromLTRB(0, groundTop, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(primary, Colors.white, 0.76)!,
            Color.lerp(primary, Colors.white, 0.84)!,
          ],
        ).createShader(Rect.fromLTRB(0, groundTop, w, h)),
    );

    final dark = Color.lerp(primary, Colors.white, 0.68)!;
    final light = Color.lerp(primary, Colors.white, 0.88)!;
    const mounds = <(double, double, double)>[
      // (xFrac del centro, yFrac del centro, anchoFrac)
      (0.15, 0.33, 0.75),
      (0.80, 0.36, 0.80),
      (0.45, 0.45, 0.90),
      (0.05, 0.55, 0.70),
      (0.90, 0.58, 0.75),
      (0.35, 0.67, 0.85),
      (0.85, 0.74, 0.70),
      (0.20, 0.81, 0.80),
      (0.65, 0.89, 0.90),
      (0.10, 0.96, 0.75),
      (0.90, 0.99, 0.80),
    ];
    for (var i = 0; i < mounds.length; i++) {
      final (fx, fy, fw) = mounds[i];
      final tone = i.isEven ? dark : light;
      final rect = Rect.fromCenter(
        center: Offset(w * fx, h * fy),
        width: w * fw,
        height: h * 0.055,
      );
      canvas.drawOval(rect, Paint()..color = tone.withValues(alpha: 0.50));
      // Cresta apenas iluminada hacia el sol.
      canvas.drawOval(
        rect.translate(-w * 0.02, -h * 0.007).deflate(6),
        Paint()..color = Colors.white.withValues(alpha: 0.08),
      );
    }
  }

  void _grassTuft(Canvas canvas, Offset base, double s) {
    final paint = Paint()
      ..color = Color.lerp(primary, Colors.black, 0.15)!.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final (dx, lean) in [(-4.0, -2.5), (0.0, 0.0), (4.0, 2.5)]) {
      final p = Path()
        ..moveTo(base.dx + dx, base.dy)
        ..quadraticBezierTo(
          base.dx + dx + lean * 0.4,
          base.dy - s * 0.6,
          base.dx + dx + lean,
          base.dy - s,
        );
      canvas.drawPath(p, paint);
    }
  }

  void _bush(Canvas canvas, Offset base, double s) {
    // Sombra de contacto.
    canvas.drawOval(
      Rect.fromCenter(
        center: base.translate(s * 0.1, s * 0.12),
        width: s * 2.4,
        height: s * 0.5,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    final dark = Color.lerp(primary, Colors.black, 0.15)!;
    final mid = Color.lerp(primary, Colors.white, 0.10)!;
    final lit = Color.lerp(primary, Colors.white, 0.42)!;
    // Tres montículos solapados.
    for (final (dx, dy, r) in [
      (-0.7, 0.0, 0.62),
      (0.7, 0.0, 0.62),
      (0.0, -0.35, 0.75),
    ]) {
      final c = base.translate(s * dx, s * dy - s * 0.3);
      canvas.drawCircle(c.translate(2, 3), s * r, Paint()..color = dark);
      canvas.drawCircle(c, s * r, Paint()..color = mid);
      canvas.drawCircle(
        c.translate(-s * 0.18, -s * 0.18),
        s * r * 0.5,
        Paint()..color = lit.withValues(alpha: 0.8),
      );
    }
  }

  void _tree(Canvas canvas, Offset base, double s) {
    // Sombra de contacto en el suelo.
    canvas.drawOval(
      Rect.fromCenter(
        center: base.translate(s * 0.15, s * 0.08),
        width: s * 1.9,
        height: s * 0.42,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // Tronco levemente cónico.
    final trunk = Path()
      ..moveTo(base.dx - s * 0.16, base.dy)
      ..lineTo(base.dx - s * 0.09, base.dy - s * 0.75)
      ..lineTo(base.dx + s * 0.09, base.dy - s * 0.75)
      ..lineTo(base.dx + s * 0.16, base.dy)
      ..close();
    canvas.drawPath(trunk, Paint()..color = const Color(0xFF8D6E63));
    // Lado en sombra del tronco.
    canvas.drawPath(
      Path()
        ..moveTo(base.dx + s * 0.02, base.dy)
        ..lineTo(base.dx + s * 0.02, base.dy - s * 0.75)
        ..lineTo(base.dx + s * 0.09, base.dy - s * 0.75)
        ..lineTo(base.dx + s * 0.16, base.dy)
        ..close(),
      Paint()..color = const Color(0xFF6D554C),
    );

    // Copa frondosa: racimo de lóbulos con sombra, cuerpo y brillo.
    final c = base.translate(0, -s * 1.15);
    const lobes = <(double, double, double)>[
      // (dx, dy, radio) en fracciones de s
      (-0.52, 0.10, 0.52),
      (0.52, 0.10, 0.52),
      (-0.28, -0.40, 0.50),
      (0.28, -0.40, 0.50),
      (0.0, -0.10, 0.68),
    ];
    final shade = Color.lerp(primary, Colors.black, 0.25)!;
    final body = primary;
    final lit = Color.lerp(primary, Colors.white, 0.35)!;
    for (final (dx, dy, r) in lobes) {
      canvas.drawCircle(
        c.translate(s * dx + 2.5, s * dy + 3.5),
        s * r,
        Paint()..color = shade,
      );
    }
    for (final (dx, dy, r) in lobes) {
      canvas.drawCircle(
        c.translate(s * dx, s * dy),
        s * r,
        Paint()..color = body,
      );
    }
    for (final (dx, dy, r) in lobes) {
      canvas.drawCircle(
        c.translate(s * dx - s * 0.15, s * dy - s * 0.18),
        s * r * 0.45,
        Paint()..color = lit.withValues(alpha: 0.75),
      );
    }

    // Hojitas: motitas claras y oscuras salpicadas sobre la copa.
    final leafDark = Paint()..color = shade.withValues(alpha: 0.8);
    final leafLight = Paint()..color = lit;
    const specks = <(double, double, bool)>[
      (-0.55, -0.10, true),
      (-0.20, 0.28, true),
      (0.42, -0.05, true),
      (0.10, -0.55, true),
      (-0.38, -0.48, false),
      (0.55, -0.35, false),
      (0.25, 0.30, false),
      (-0.05, 0.05, false),
      (0.65, 0.18, true),
      (-0.70, 0.22, false),
    ];
    for (final (dx, dy, isLight) in specks) {
      canvas.drawCircle(
        c.translate(s * dx, s * dy),
        s * 0.07,
        isLight ? leafLight : leafDark,
      );
    }
  }

  /// Luciérnaga: punto brillante con halo, parpadeando fuera de fase.
  void _firefly(Canvas canvas, Offset pos, double t, double phase) {
    final tw = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(2 * math.pi * (t + phase)));
    const amber = Color(0xFFFFD54F);
    canvas.drawCircle(
      pos,
      9,
      Paint()
        ..color = amber.withValues(alpha: 0.16 * tw)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
      pos,
      4.5,
      Paint()..color = amber.withValues(alpha: 0.35 * tw),
    );
    canvas.drawCircle(
      pos,
      2.2,
      Paint()..color = const Color(0xFFFFF3C4).withValues(alpha: 0.95 * tw),
    );
  }

  /// Destello mágico: cruz de cuatro puntas que aparece y desaparece.
  void _sparkle(Canvas canvas, Offset pos, double t, double phase) {
    final tw = 0.5 + 0.5 * math.sin(2 * math.pi * (t + phase));
    if (tw < 0.25) return;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75 * tw)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final r = 4.0 + 3.0 * tw;
    canvas.drawLine(pos.translate(-r, 0), pos.translate(r, 0), paint);
    canvas.drawLine(pos.translate(0, -r), pos.translate(0, r), paint);
  }

  @override
  bool shouldRepaint(_SceneryPainter oldDelegate) =>
      oldDelegate.primary != primary;
}
