import 'package:flutter/material.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';
import 'package:jarvis_os/shared/models/chat_models.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? JarvisColors.electricBlue.withOpacity(0.15)
              : JarvisColors.cardBlack.withOpacity(0.7),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: Border.all(
            color: (isUser ? JarvisColors.electricBlue : JarvisColors.cyan).withOpacity(0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser)
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.smart_toy, color: JarvisColors.cyan.withOpacity(0.7), size: 12),
                    const SizedBox(width: 4),
                    Text(
                      'JARVIS',
                      style: TextStyle(
                        color: JarvisColors.cyan.withOpacity(0.7),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              message.content,
              style: TextStyle(
                color: isUser ? JarvisColors.textPrimary : JarvisColors.textAccent,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${message.createdAt.hour.toString().padLeft(2, '0')}:${message.createdAt.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                color: JarvisColors.textSecondary.withOpacity(0.4),
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
