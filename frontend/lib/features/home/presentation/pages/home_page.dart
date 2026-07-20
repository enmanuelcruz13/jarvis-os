import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';
import 'package:jarvis_os/core/constants/app_constants.dart';
import 'package:jarvis_os/shared/providers/jarvis_provider.dart';
import 'package:jarvis_os/features/home/presentation/widgets/jarvis_core.dart';
import 'package:jarvis_os/features/home/presentation/widgets/info_panel.dart';
import 'package:jarvis_os/features/home/presentation/widgets/conversation_history.dart';
import 'package:jarvis_os/features/home/presentation/widgets/mic_button.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jarvisState = ref.watch(jarvisStateProvider);

    return Scaffold(
      backgroundColor: JarvisColors.primaryBlack,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeController,
          child: Stack(
            children: [
              Positioned.fill(
                child: _buildBackgroundGradient(),
              ),
              Column(
                children: [
                  _buildTopBar(jarvisState),
                  Expanded(
                    child: _buildMainContent(jarvisState),
                  ),
                  _buildBottomBar(jarvisState),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundGradient() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.5,
          colors: [
            JarvisColors.electricBlueDark,
            JarvisColors.primaryBlack,
          ],
          stops: [0.0, 0.7],
        ),
      ),
    );
  }

  Widget _buildTopBar(JarvisState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: JarvisColors.cyan,
                      fontSize: 14,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: state.isConnected ? JarvisColors.success : JarvisColors.error,
                      boxShadow: [
                        BoxShadow(
                          color: (state.isConnected ? JarvisColors.success : JarvisColors.error)
                              .withOpacity(0.5),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    state.isConnected ? 'EN LÍNEA' : 'DESCONECTADO',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: state.isConnected ? JarvisColors.success : JarvisColors.error,
                          fontSize: 10,
                        ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: JarvisColors.cyan, size: 20),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(JarvisState state) {
    return Column(
      children: [
        Expanded(
          flex: 2,
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: InfoPanel(
                  side: PanelSide.left,
                ),
              ),
              Expanded(
                flex: 2,
                child: JarviSCore(
                  isListening: state.isListening,
                  isThinking: state.isThinking,
                  status: state.status,
                ),
              ),
              Expanded(
                flex: 1,
                child: InfoPanel(
                  side: PanelSide.right,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: ConversationHistory(
            messages: state.messages,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(JarvisState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _getStatusText(state),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: JarvisColors.textAccent,
                  fontSize: 12,
                ),
          ),
          const SizedBox(height: 16),
          MicButton(
            isListening: state.isListening,
            isThinking: state.isThinking,
          ),
        ],
      ),
    );
  }

  String _getStatusText(JarvisState state) {
    if (state.isThinking) return AppConstants.thinkingMessage;
    if (state.isListening) return AppConstants.listeningMessage;
    if (!state.isConnected) return 'Conectando a JARVIS...';
    return AppConstants.welcomeMessage;
  }
}
