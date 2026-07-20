import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';
import 'package:jarvis_os/shared/providers/jarvis_provider.dart';

class MicButton extends ConsumerStatefulWidget {
  final bool isListening;
  final bool isThinking;

  const MicButton({
    super.key,
    this.isListening = false,
    this.isThinking = false,
  });

  @override
  ConsumerState<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends ConsumerState<MicButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void didUpdateWidget(covariant MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isListening && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(jarvisStateProvider.notifier);

    return GestureDetector(
      onTap: () {
        if (widget.isThinking) return;

        if (widget.isListening) {
          notifier.stopListening();
        } else {
          notifier.startListening();
        }
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = 1.0 + (widget.isListening ? _controller.value * 0.15 : 0);

          return Transform.scale(
            scale: scale,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: widget.isListening
                      ? [JarvisColors.cyan, JarvisColors.electricBlue]
                      : widget.isThinking
                          ? [JarvisColors.electricBlue, JarvisColors.electricBlueDark]
                          : [JarvisColors.electricBlueDark, JarvisColors.electricBlue],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (widget.isListening ? JarvisColors.cyan : JarvisColors.electricBlue)
                        .withOpacity(widget.isListening ? 0.6 : 0.3),
                    blurRadius: widget.isListening ? 30 : 15,
                    spreadRadius: widget.isListening ? 5 : 2,
                  ),
                ],
              ),
              child: Center(
                child: widget.isThinking
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        widget.isListening ? Icons.mic : Icons.mic_none,
                        color: Colors.white,
                        size: 28,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
