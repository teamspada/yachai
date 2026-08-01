import 'package:flutter/material.dart';

import '../../../shared/widgets/star_row.dart';
import '../route_models.dart';

/// Nodo circular de nivel en el mapa (72 px): candado si está bloqueado,
/// número con pulso si está disponible, check + estrellas si está completo.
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

    final node = Container(
      width: LevelNode.diameter,
      height: LevelNode.diameter,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Center(child: center),
    );

    return GestureDetector(
      onTap: widget.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(scale: _pulse, child: node),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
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
