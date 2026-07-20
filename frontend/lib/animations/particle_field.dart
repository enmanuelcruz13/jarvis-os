import 'dart:math';
import 'package:flutter/material.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';

class ParticleField extends StatefulWidget {
  final int particleCount;
  final bool isActive;

  const ParticleField({
    super.key,
    this.particleCount = 50,
    this.isActive = true,
  });

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<ParticleField> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;

  @override
  void initState() {
    super.initState();
    _particles = List.generate(
      widget.particleCount,
      (_) => Particle(),
    );
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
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
          painter: ParticlePainter(
            particles: _particles,
            isActive: widget.isActive,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class Particle {
  late double x;
  late double y;
  late double vx;
  late double vy;
  late double size;
  late double opacity;
  late Color color;

  Particle() {
    _randomize();
  }

  void _randomize() {
    x = Random().nextDouble();
    y = Random().nextDouble();
    vx = (Random().nextDouble() - 0.5) * 0.002;
    vy = (Random().nextDouble() - 0.5) * 0.002;
    size = Random().nextDouble() * 3 + 1;
    opacity = Random().nextDouble() * 0.6 + 0.1;
    color = Random().nextBool() ? JarvisColors.cyan : JarvisColors.electricBlue;
  }

  void update() {
    x += vx;
    y += vy;

    if (x < 0 || x > 1 || y < 0 || y > 1) {
      _randomize();
    }
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final bool isActive;

  ParticlePainter({required this.particles, required this.isActive});

  @override
  void paint(Canvas canvas, Size size) {
    if (!isActive) return;

    for (final particle in particles) {
      particle.update();

      final paint = Paint()
        ..color = particle.color.withOpacity(particle.opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, particle.size);

      final center = Offset(
        particle.x * size.width,
        particle.y * size.height,
      );

      canvas.drawCircle(center, particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}
