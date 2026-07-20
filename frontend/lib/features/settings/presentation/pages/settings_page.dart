import 'package:flutter/material.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JarvisColors.primaryBlack,
      appBar: AppBar(
        title: const Text('CONFIGURACIÓN'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: JarvisColors.cyan),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection('GENERAL', [
            _SettingsTile(
              icon: Icons.language,
              title: 'Idioma',
              subtitle: 'Español',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.volume_up,
              title: 'Voz habilitada',
              subtitle: 'Activar respuesta por voz',
              trailing: Switch(
                value: true,
                onChanged: (_) {},
                activeColor: JarvisColors.cyan,
              ),
            ),
            _SettingsTile(
              icon: Icons.mic,
              title: 'Activación por voz',
              subtitle: '"Hola Jarvis"',
              trailing: Switch(
                value: true,
                onChanged: (_) {},
                activeColor: JarvisColors.cyan,
              ),
            ),
          ]),
          const SizedBox(height: 24),
          _buildSection('IA', [
            _SettingsTile(
              icon: Icons.smart_toy,
              title: 'Modelo de IA',
              subtitle: 'GPT-4o',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.memory,
              title: 'Memoria',
              subtitle: 'Gestión de contexto',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.build,
              title: 'Herramientas',
              subtitle: 'Configurar herramientas disponibles',
              onTap: () {},
            ),
          ]),
          const SizedBox(height: 24),
          _buildSection('CONECTIVIDAD', [
            _SettingsTile(
              icon: Icons.wifi,
              title: 'Servidor',
              subtitle: 'http://10.0.2.2:8000',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.api,
              title: 'API Key',
              subtitle: 'Configurar clave OpenAI',
              onTap: () {},
            ),
          ]),
          const SizedBox(height: 24),
          _buildSection('SOBRE', [
            _SettingsTile(
              icon: Icons.info_outline,
              title: 'JARVIS OS',
              subtitle: 'Versión 1.0.0',
              onTap: () {},
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: JarvisColors.cyan.withOpacity(0.5),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: JarvisColors.cardBlack.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: JarvisColors.electricBlue.withOpacity(0.15)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: JarvisColors.cyan, size: 20),
      title: Text(title, style: const TextStyle(color: JarvisColors.textPrimary, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(color: JarvisColors.textSecondary.withOpacity(0.6), fontSize: 11)),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: JarvisColors.textSecondary, size: 18),
      onTap: onTap,
    );
  }
}
