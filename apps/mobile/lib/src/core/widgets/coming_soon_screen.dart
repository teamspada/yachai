import 'package:flutter/material.dart';

import '../../shared/yachi/yachi_poses.dart';

/// Generic placeholder shown for tabs whose real screen isn't built yet
/// (Ruta, Biblioteca). Meant to be swapped out by whoever owns that feature.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.message,
    this.pose = YachiPose.thinking,
  });

  final String title;
  final String message;
  final YachiPose pose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              YachiImage(pose: pose, height: 160),
              const SizedBox(height: 16),
              Text(title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
