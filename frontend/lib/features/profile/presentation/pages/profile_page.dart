import 'package:flutter/material.dart';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JarvisColors.primaryBlack,
      appBar: AppBar(
        title: const Text('PERFIL'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: JarvisColors.cyan),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [JarvisColors.electricBlue, JarvisColors.cyan],
                ),
                boxShadow: JarvisColors.glowShadow,
              ),
              child: const Center(
                child: Icon(Icons.person, color: Colors.white, size: 50),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'USUARIO',
              style: TextStyle(
                color: JarvisColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'usuario@jarvis.os',
              style: TextStyle(
                color: JarvisColors.textSecondary.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
