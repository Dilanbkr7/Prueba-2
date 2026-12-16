import 'package:flutter/material.dart';

import '../controllers/fall_controller.dart';
import '../core/theme/app_theme.dart';
import 'climber_screen.dart';
import 'rescuer_screen.dart';

class HomeScreen extends StatelessWidget {
  final FallController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 35),
              const Icon(
                Icons.landscape_rounded,
                color: AppTheme.primary,
                size: 65,
              ),
              const SizedBox(height: 24),
              const Text(
                'RESCATE',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                ),
              ),
              const Text(
                'ANDINO',
                style: TextStyle(
                  fontSize: 38,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Tecnología para proteger cada ascenso.',
                style: TextStyle(color: AppTheme.muted, fontSize: 16),
              ),
              const SizedBox(height: 35),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1000',
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 210,
                    color: AppTheme.surface,
                    child: const Icon(
                      Icons.landscape,
                      size: 80,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 35),
              const Text(
                'SELECCIONA TU ROL',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 18),
              _RoleCard(
                icon: Icons.hiking,
                title: 'ANDINISTA',
                subtitle: 'Inicia tu ascenso y comparte tu seguridad.',
                color: AppTheme.primary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ClimberScreen(controller: controller),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              _RoleCard(
                icon: Icons.health_and_safety,
                title: 'RESCATISTA',
                subtitle: 'Supervisa expediciones y atiende alertas.',
                color: AppTheme.accent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RescuerScreen(controller: controller),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              const Center(
                child: Text(
                  'SISTEMA DE SEGURIDAD DE MONTAÑA',
                  style: TextStyle(
                    color: AppTheme.muted,
                    fontSize: 10,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 38),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 17),
          ],
        ),
      ),
    );
  }
}
