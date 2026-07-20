import 'package:flutter/material.dart';
import 'package:jarvis_os/animations/jarvis_circle.dart';
import 'package:jarvis_os/animations/wave_animation.dart';
import 'package:jarvis_os/animations/glow_text.dart';
import 'package:jarvis_os/animations/particle_field.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';
import 'package:jarvis_os/core/constants/app_constants.dart';

class JarviSCore extends StatelessWidget {
  final bool isListening;
  final bool isThinking;
  final String status;

  const JarviSCore({
    super.key,
    this.isListening = false,
    this.isThinking = false,
    this.status = 'idle',
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: ParticleField(
            isActive: isListening || isThinking,
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WaveAnimation(
              isActive: isListening,
              height: 40,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              height: 200,
              child: JarvisCircle(
                size: 200,
                isActive: status != 'idle',
                isListening: isListening,
                isThinking: isThinking,
              ),
            ),
            const SizedBox(height: 20),
            GlowText(
              text: _getDisplayText(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: JarvisColors.textAccent,
                    fontSize: 16,
                  ),
              glowColor: isListening ? JarvisColors.cyan : JarvisColors.electricBlue,
            ),
            WaveAnimation(
              isActive: isThinking,
              height: 40,
            ),
          ],
        ),
      ],
    );
  }

  String _getDisplayText() {
    if (isThinking) return AppConstants.thinkingMessage;
    if (isListening) return AppConstants.listeningMessage;
    return AppConstants.welcomeMessage;
  }
}
