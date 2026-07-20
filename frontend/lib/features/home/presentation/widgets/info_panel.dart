import 'package:flutter/material.dart';
import 'dart:async';
import 'package:jarvis_os/core/theme/jarvis_theme.dart';

enum PanelSide { left, right }

class InfoPanel extends StatefulWidget {
  final PanelSide side;

  const InfoPanel({super.key, required this.side});

  @override
  State<InfoPanel> createState() => _InfoPanelState();
}

class _InfoPanelState extends State<InfoPanel> {
  late Timer _timer;
  String _time = '';
  String _date = '';
  String _weather = '22°C Soleado';
  String _cpu = '23%';
  String _ram = '4.2 GB';
  String _battery = '85%';
  String _internet = 'WiFi';

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      _date = '${now.day}/${now.month}/${now.year}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.side == PanelSide.left
        ? [
            _PanelItem(icon: Icons.access_time, label: 'Hora', value: _time),
            _PanelItem(icon: Icons.calendar_today, label: 'Fecha', value: _date),
            _PanelItem(icon: Icons.wb_sunny, label: 'Clima', value: _weather),
          ]
        : [
            _PanelItem(icon: Icons.memory, label: 'CPU', value: _cpu),
            _PanelItem(icon: Icons.storage, label: 'RAM', value: _ram),
            _PanelItem(icon: Icons.battery_std, label: 'Batería', value: _battery),
            _PanelItem(icon: Icons.wifi, label: 'Internet', value: _internet),
          ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: items.map((item) => _buildPanelItem(item)).toList(),
      ),
    );
  }

  Widget _buildPanelItem(_PanelItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: JarvisColors.cardBlack.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: JarvisColors.electricBlue.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: JarvisColors.glowShadow.map((s) => BoxShadow(
          color: s.color.withOpacity(0.05),
          blurRadius: s.blurRadius,
          spreadRadius: s.spreadRadius,
        )).toList(),
      ),
      child: Column(
        children: [
          Icon(
            item.icon,
            color: JarvisColors.cyan.withOpacity(0.7),
            size: 16,
          ),
          const SizedBox(height: 4),
          Text(
            item.value,
            style: const TextStyle(
              color: JarvisColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            item.label,
            style: TextStyle(
              color: JarvisColors.textSecondary.withOpacity(0.6),
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelItem {
  final IconData icon;
  final String label;
  final String value;

  _PanelItem({required this.icon, required this.label, required this.value});
}
