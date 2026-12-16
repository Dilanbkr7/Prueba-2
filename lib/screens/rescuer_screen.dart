import 'package:flutter/material.dart';

import '../controllers/fall_controller.dart';
import '../core/theme/app_theme.dart';

class RescuerScreen extends StatelessWidget {
  final FallController controller;

  const RescuerScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final emergency = controller.isEmergency;
        final countdown = controller.isCountingDown;

        return Scaffold(
          appBar: AppBar(
            title: const Text('CENTRO DE RESCATE'),
            actions: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.logout),
                tooltip: 'Salir',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PANEL DE OPERACIONES',
                  style: TextStyle(
                    color: AppTheme.muted,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _overviewCard(emergency, countdown),
                const SizedBox(height: 20),
                _climberCard(),
                const SizedBox(height: 20),
                _alertCard(emergency, countdown),
                const SizedBox(height: 20),
                const Text(
                  'REGISTRO DE EVENTOS',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                _eventList(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _overviewCard(bool emergency, bool countdown) {
    final color = emergency
        ? AppTheme.danger
        : countdown
        ? AppTheme.accent
        : AppTheme.success;

    final label = emergency
        ? 'EMERGENCIA'
        : countdown
        ? 'ALERTA EN VALIDACIÓN'
        : 'OPERACIÓN NORMAL';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ESTADO DE LA EXPEDICIÓN',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Icon(Icons.circle, color: color, size: 13),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _climberCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_pin_circle, color: AppTheme.primary, size: 25),
              SizedBox(width: 10),
              Text(
                'ANDINISTA CONECTADO',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 155,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map_outlined, color: AppTheme.primary, size: 48),
                SizedBox(height: 10),
                Text('MAPA GPS', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Text(
                  'Pendiente de conectar ubicación',
                  style: TextStyle(color: AppTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          const Row(
            children: [
              Icon(Icons.location_on, color: AppTheme.muted),
              SizedBox(width: 8),
              Text(
                'Ubicación: esperando GPS',
                style: TextStyle(color: AppTheme.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _alertCard(bool emergency, bool countdown) {
    if (!emergency && !countdown) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(Icons.verified_user, color: AppTheme.success),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Sin alertas de emergencia pendientes.',
                  style: TextStyle(color: AppTheme.success),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final color = emergency ? AppTheme.danger : AppTheme.accent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            emergency ? 'EMERGENCIA CONFIRMADA' : 'POSIBLE CAÍDA',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            emergency
                ? 'El andinista no confirmó que está bien.'
                : 'Esperando confirmación del andinista.',
          ),
          if (countdown) ...[
            const SizedBox(height: 10),
            Text(
              'Tiempo restante: ${controller.countdown} segundos',
              style: TextStyle(color: color),
            ),
          ],
          if (emergency) ...[
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: controller.resetEmergency,
              icon: const Icon(Icons.check_circle),
              label: const Text('RESTABLECER ALERTA'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.success,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _eventList() {
    if (controller.events.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text(
            'No existen eventos registrados.',
            style: TextStyle(color: AppTheme.muted),
          ),
        ),
      );
    }

    return Column(
      children: controller.events.map((event) {
        final isEmergency = event.contains('EMERGENCIA');
        final isFall = event.contains('POSIBLE CAÍDA');

        final color = isEmergency
            ? AppTheme.danger
            : isFall
            ? AppTheme.accent
            : AppTheme.success;

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.circle, color: color, size: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Text(event, style: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
