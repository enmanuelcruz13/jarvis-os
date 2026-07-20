import 'dart:math';
import 'package:flutter/material.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';

class JarvisCircle extends StatefulWidget {
  final double size;
  final bool isActive;
  final bool isListening;
  final bool isThinking;
  final VoidCallback? onTap;

  const JarvisCircle({
    super.key,
    this.size = 200,
    this.isActive = false,
    this.isListening = false,
    this.isThinking = false,
    this.onTap,
  });

  @override
  State<JarvisCircle> createState() => _JarvisCircleState();
}

class _JarvisCircleState extends State<JarvisCircle> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.isListening
        ? JarvisColors.cyan
        : widget.isThinking
            ? JarvisColors.electricBlue
            : JarvisColors.electricBlueDark;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseController, _rotateController, _glowController]),
        builder: (context, child) {
          final pulseValue = _pulseController.value;
          final rotateValue = _rotateController.value;
          final glowValue = _glowController.value;

          return CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _JarvisCirclePainter(
              baseColor: baseColor,
              pulseValue: pulseValue,
              rotateValue: rotateValue,
              glowValue: glowValue,
              isActive: widget.isActive,
              isListening: widget.isListening,
              isThinking: widget.isThinking,
            ),
          );
        },
      ),
    );
  }
}

class _JarvisCirclePainter extends CustomPainter {
  final Color baseColor;
  final double pulseValue;
  final double rotateValue;
  final double glowValue;
  final bool isActive;
  final bool isListening;
  final bool isThinking;

  _JarvisCirclePainter({
    required this.baseColor,
    required this.pulseValue,
    required this.rotateValue,
    required this.glowValue,
    required this.isActive,
    required this.isListening,
    required this.isThinking,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    _drawOuterGlow(canvas, center, radius);
    _drawRotatingArcs(canvas, center, radius);
    _drawPulseRings(canvas, center, radius);
    _drawInnerCircle(canvas, center, radius);
    _drawCenterDot(canvas, center, radius);
  }

  void _drawOuterGlow(Canvas canvas, Offset center, double radius) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          baseColor.withOpacity(0.3 * glowValue),
          baseColor.withOpacity(0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.5));

    canvas.drawCircle(center, radius * 1.5, glowPaint);
  }

  void _drawRotatingArcs(Canvas canvas, Offset center, double radius) {
    final arcPaint = Paint()
      ..color = JarvisColors.cyan.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final arcRadius = radius * 0.9;

    for (int i = 0; i < 4; i++) {
      final startAngle = (rotateValue * 2 * pi) + (i * pi / 2);
      final sweepAngle = pi / 4;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: arcRadius),
        startAngle,
        sweepAngle,
        false,
        arcPaint,
      );
    }

    final innerArcPaint = Paint()
      ..color = JarvisColors.electricBlue.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final innerArcRadius = radius * 0.75;

    for (int i = 0; i < 3; i++) {
      final startAngle = -(rotateValue * 2 * pi) + (i * 2 * pi / 3);
      final sweepAngle = pi / 6;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: innerArcRadius),
        startAngle,
        sweepAngle,
        false,
        innerArcPaint,
      );
    }
  }

  void _drawPulseRings(Canvas canvas, Offset center, double radius) {
    if (!isListening && !isThinking) return;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (int i = 0; i < 3; i++) {
      final progress = (pulseValue + i * 0.33) % 1.0;
      final ringRadius = radius * (0.5 + progress * 0.6);
      final opacity = (1.0 - progress) * 0.5;

      ringPaint.color = baseColor.withOpacity(opacity);

      canvas.drawCircle(center, ringRadius, ringPaint);
    }
  }

  void _drawInnerCircle(Canvas canvas, Offset center, double radius) {
    final innerPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          JarvisColors.secondaryBlack,
          JarvisColors.primaryBlack,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.45));

    final borderPaint = Paint()
      ..color = baseColor.withOpacity(0.5 + 0.3 * pulseValue)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, radius * 0.45, innerPaint);
    canvas.drawCircle(center, radius * 0.45, borderPaint);
  }

  void _drawCenterDot(Canvas canvas, Offset center, double radius) {
    final dotPaint = Paint()
      ..color = isListening
          ? JarvisColors.cyan
          : isThinking
              ? JarvisColors.electricBlueLight
              : JarvisColors.electricBlue
      ..style = PaintingStyle.fill;

    final dotRadius = radius * 0.05 + (isListening ? radius * 0.02 * pulseValue : 0);
    canvas.drawCircle(center, dotRadius, dotPaint);

    final dotGlowPaint = Paint()
      ..color = dotPaint.color.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, dotRadius * 2, dotGlowPaint);
  }

  @override
  bool shouldRepaint(covariant _JarvisCirclePainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.rotateValue != rotateValue ||
        oldDelegate.glowValue != glowValue ||
        oldDelegate.isActive != isActive ||
        oldDelegate.isListening != isListening ||
        oldDelegate.isThinking != isThinking;
  }
}
