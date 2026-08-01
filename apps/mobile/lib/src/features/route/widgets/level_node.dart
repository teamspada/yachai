import 'package:flutter/material.dart';

import '../../../shared/widgets/star_row.dart';
import '../route_models.dart';

/// Nodo circular de nivel en el mapa (72 px), con volumen 2.5D: una "cara
/// lateral" oscura debajo de la cara superior (iluminada desde arriba a la
/// izquierda) le da grosor de ficha; al presionarlo, la cara superior baja
/// como un botón físico.
class LevelNode extends StatefulWidget {
  const LevelNode({
    super.key,
    required this.order,
    required this.title,
    required this.status,
    required this.maxStars,
    required this.starsEarned,
    this.onTap,
  });

  static const double diameter = 72;

  /// Grosor de la ficha (desplazamiento de la cara lateral).
  static const double depth = 7;

  final int order;
  final String title;
  final LevelNodeStatus status;
  final int maxStars;
  final int starsEarned;
  final VoidCallback? onTap;

  @override
  State<LevelNode> createState() => _LevelNodeState();
}

class _LevelNodeState extends State<LevelNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.96,
    upperBound: 1.06,
  );

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    if (widget.status == LevelNodeStatus.unlocked) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant LevelNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == LevelNodeStatus.unlocked && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (widget.status != LevelNodeStatus.unlocked) {
      _pulse
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final (Color fill, Widget center) = switch (widget.status) {
      LevelNodeStatus.locked => (
        const Color(0xFFBDBDBD),
        const Icon(Icons.lock_rounded, color: Colors.white, size: 28),
      ),
      LevelNodeStatus.unlocked => (
        scheme.primary,
        Text(
          '${widget.order}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      LevelNodeStatus.completed => (
        scheme.primary,
        const Icon(Icons.check_rounded, color: Colors.white, size: 34),
      ),
    };

    const d = LevelNode.diameter;
    const depth = LevelNode.depth;
    final side = Color.lerp(fill, Colors.black, 0.38)!;
    final lit = Color.lerp(fill, Colors.white, 0.38)!;
    final pressOffset = _pressed ? depth * 0.7 : 0.0;

    final node = SizedBox(
      width: d,
      height: d + depth,
      child: Stack(
        children: [
          // Cara lateral: el grosor de la ficha.
          Positioned(
            top: depth,
            child: Container(
              width: d,
              height: d,
              decoration: BoxDecoration(color: side, shape: BoxShape.circle),
            ),
          ),
          // Cara superior, iluminada desde arriba a la izquierda.
          AnimatedPositioned(
            duration: const Duration(milliseconds: 70),
            top: pressOffset,
            child: Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.35, -0.45),
                  radius: 1.15,
                  colors: [lit, fill, side],
                  stops: const [0.0, 0.72, 1.0],
                ),
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Center(child: center),
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(scale: _pulse, child: node),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              widget.title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          if (widget.status == LevelNodeStatus.completed) ...[
            const SizedBox(height: 2),
            StarRow(earned: widget.starsEarned, total: widget.maxStars),
          ],
        ],
      ),
    );
  }
}
