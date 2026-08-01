import 'package:flutter/material.dart';

/// A colored circle avatar showing an emoji/icon glyph. Used both for the
/// predefined avatar picker and the profile avatar shown in the app bar.
///
/// This widget is intentionally generic (color + glyph) rather than aware of
/// `avatar_id` strings, so `core/` has no dependency on `features/onboarding`.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.color,
    required this.emoji,
    this.size = 48,
    this.selected = false,
  });

  final Color color;
  final String emoji;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: selected
            ? Border.all(color: Theme.of(context).colorScheme.primary, width: 3)
            : null,
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        emoji,
        style: TextStyle(fontSize: size * 0.5),
      ),
    );
  }
}
