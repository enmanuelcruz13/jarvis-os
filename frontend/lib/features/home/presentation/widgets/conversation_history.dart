import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';
import 'package:jarvis_os/shared/models/chat_models.dart';
import 'package:jarvis_os/shared/providers/jarvis_provider.dart';
import 'package:jarvis_os/features/chat/presentation/widgets/message_bubble.dart';

class ConversationHistory extends ConsumerStatefulWidget {
  final List<ChatMessage> messages;

  const ConversationHistory({super.key, required this.messages});

  @override
  ConsumerState<ConversationHistory> createState() => _ConversationHistoryState();
}

class _ConversationHistoryState extends ConsumerState<ConversationHistory> {
  final ScrollController _scrollController = TextEditingController() as ScrollController;
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void didUpdateWidget(covariant ConversationHistory oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length > oldWidget.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: JarvisColors.cardBlack.withOpacity(0.3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(
          color: JarvisColors.electricBlue.withOpacity(0.15),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.chat_bubble_outline, color: JarvisColors.cyan.withOpacity(0.5), size: 14),
                const SizedBox(width: 8),
                Text(
                  'CONVERSACIÓN',
                  style: TextStyle(
                    color: JarvisColors.cyan.withOpacity(0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const Spacer(),
                if (widget.messages.isNotEmpty)
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: JarvisColors.error.withOpacity(0.5), size: 14),
                    onPressed: () {
                      ref.read(jarvisStateProvider.notifier).clearMessages();
                    },
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: JarvisColors.electricBlue, indent: 16, endIndent: 16),
          Expanded(
            child: widget.messages.isEmpty
                ? _buildEmptyState()
                : _buildMessageList(),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mic_none, color: JarvisColors.cyan.withOpacity(0.2), size: 40),
          const SizedBox(height: 12),
          Text(
            'Inicia una conversación con JARVIS',
            style: TextStyle(
              color: JarvisColors.textSecondary.withOpacity(0.4),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: widget.messages.length,
      itemBuilder: (context, index) {
        final message = widget.messages[index];
        return MessageBubble(message: message);
      },
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: JarvisColors.secondaryBlack,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: JarvisColors.electricBlue.withOpacity(0.3),
                ),
              ),
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                style: const TextStyle(color: JarvisColors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Escribe un mensaje...',
                  hintStyle: TextStyle(color: JarvisColors.textSecondary.withOpacity(0.5), fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onSubmitted: _sendMessage,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [JarvisColors.electricBlue, JarvisColors.cyan],
              ),
            ),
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
    _focusNode.unfocus();
  }
}
