import 'package:flutter/material.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';

class GlowText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color glowColor;
  final double glowRadius;

  const GlowText({
    super.key,
    required this.text,
    this.style,
    this.glowColor = JarvisColors.cyan,
    this.glowRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: (style ?? Theme.of(context).textTheme.bodyLarge)?.copyWith(
        shadows: [
          Shadow(
            color: glowColor.withOpacity(0.8),
            blurRadius: glowRadius,
          ),
          Shadow(
            color: glowColor.withOpacity(0.4),
            blurRadius: glowRadius * 2,
          ),
        ],
      ),
    );
  }
}
