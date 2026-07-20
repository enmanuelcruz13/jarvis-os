import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';
import 'package:jarvis_os/shared/providers/jarvis_provider.dart';
import 'package:jarvis_os/shared/models/chat_models.dart';
import 'package:jarvis_os/features/chat/presentation/widgets/message_bubble.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jarvisState = ref.watch(jarvisStateProvider);

    return Scaffold(
      backgroundColor: JarvisColors.primaryBlack,
      appBar: AppBar(
        title: const Text('CHAT JARVIS'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: JarvisColors.cyan),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: jarvisState.messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: jarvisState.messages.length,
                    itemBuilder: (context, index) {
                      return MessageBubble(message: jarvisState.messages[index]);
                    },
                  ),
          ),
          _buildInputBar(jarvisState),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat, color: JarvisColors.cyan, size: 60),
          SizedBox(height: 16),
          Text(
            'Inicia una conversación',
            style: TextStyle(color: JarvisColors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(JarvisState state) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: JarvisColors.secondaryBlack,
        border: Border(
          top: BorderSide(color: JarvisColors.electricBlue.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              style: const TextStyle(color: JarvisColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Escribe a JARVIS...',
                hintStyle: TextStyle(color: JarvisColors.textSecondary.withOpacity(0.5)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(color: JarvisColors.electricBlue.withOpacity(0.3)),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onSubmitted: _sendMessage,
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 22,
            backgroundColor: JarvisColors.electricBlue,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
              onPressed: () => _sendMessage(_textController.text),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    ref.read(jarvisStateProvider.notifier).sendChat(text.trim());
    _textController.clear();
  }
}
