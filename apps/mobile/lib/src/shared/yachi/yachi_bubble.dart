import 'package:flutter/material.dart';

import 'yachi_poses.dart';

/// Yachi (la mascota cuy) junto a una burbuja de diálogo con colita.
class YachiBubble extends StatelessWidget {
  const YachiBubble({
    super.key,
    required this.message,
    this.yachiSize = 72,
    this.pose = YachiPose.explaining,
  });

  final String message;

  /// Alto de la ilustración. Las poses son apaisadas, así que el ancho
  /// resultante es mayor que este valor.
  final double yachiSize;

  final YachiPose pose;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        YachiImage(pose: pose, height: yachiSize),
        const SizedBox(width: 4),
        Expanded(
          child: CustomPaint(
            painter: _BubblePainter(color: Colors.white),
            child: Padding(
              // 14 extra a la izquierda para la colita de la burbuja.
              padding: const EdgeInsets.fromLTRB(26, 14, 16, 14),
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    const tail = 12.0;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(tail, 0, size.width - tail, size.height),
      const Radius.circular(18),
    );
    final tailPath = Path()
      ..moveTo(tail, size.height * 0.62)
      ..lineTo(0, size.height * 0.78)
      ..lineTo(tail, size.height * 0.9)
      ..close();

    canvas.drawRRect(body.shift(const Offset(0, 2)), shadow);
    canvas.drawRRect(body, paint);
    canvas.drawPath(tailPath, paint);
  }

  @override
  bool shouldRepaint(_BubblePainter oldDelegate) =>
      oldDelegate.color != color;
}
