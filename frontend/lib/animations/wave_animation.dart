import 'dart:math';
import 'package:flutter/material.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';

class WaveAnimation extends StatefulWidget {
  final bool isActive;
  final double height;
  final int waveCount;

  const WaveAnimation({
    super.key,
    this.isActive = false,
    this.height = 60,
    this.waveCount = 3,
  });

  @override
  State<WaveAnimation> createState() => _WaveAnimationState();
}

class _WaveAnimationState extends State<WaveAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(double.infinity, widget.height),
          painter: WavePainter(
            progress: _controller.value,
            isActive: widget.isActive,
            waveCount: widget.waveCount,
          ),
        );
      },
    );
  }
}

class WavePainter extends CustomPainter {
  final double progress;
  final bool isActive;
  final int waveCount;

  WavePainter({
    required this.progress,
    required this.isActive,
    required this.waveCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;

    for (int w = 0; w < waveCount; w++) {
      final paint = Paint()
        ..color = (w == 0 ? JarvisColors.cyan : JarvisColors.electricBlue)
            .withOpacity(isActive ? 0.6 - w * 0.15 : 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 - w * 0.5;

      final path = Path();
      final amplitude = isActive ? 15.0 - w * 3.0 : 5.0;

      path.moveTo(0, centerY);

      for (double x = 0; x <= size.width; x++) {
        final normalizedX = x / size.width;
        final wave = sin(
          (normalizedX * 3 * pi) + (progress * 2 * pi) + (w * pi / 3),
        ) * amplitude;

        path.lineTo(x, centerY + wave);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isActive != isActive;
  }
}
