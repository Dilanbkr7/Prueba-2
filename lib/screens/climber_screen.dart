import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../controllers/fall_controller.dart';
import '../core/theme/app_theme.dart';
import '../services/location_service.dart';

class ClimberScreen extends StatefulWidget {
  final FallController controller;

  const ClimberScreen({super.key, required this.controller});

  @override
  State<ClimberScreen> createState() => _ClimberScreenState();
}

class _ClimberScreenState extends State<ClimberScreen> {
  FallController get controller => widget.controller;

  final LocationService _locationService = LocationService();

  Position? _currentPosition;
  String? _locationError;
  bool _isLocationLoading = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();

    if (!controller.isSimulated) {
      controller.startRealSensor();
    }

    _startLocationTracking();
  }

  Future<void> _startLocationTracking() async {
    if (_isLocationLoading || _locationService.isTracking || _isDisposed) {
      return;
    }

    setState(() {
      _isLocationLoading = true;
      _locationError = null;
    });

    try {
      await _locationService.startTracking(
        onPosition: (position) {
          if (!mounted || _isDisposed) return;

          setState(() {
            _currentPosition = position;
            _locationError = null;
          });
        },
        onError: (error) {
          if (!mounted || _isDisposed) return;

          setState(() {
            _locationError = error.toString();
          });
        },
      );

      if (!mounted || _isDisposed) {
        _locationService.stopTracking();
        return;
      }
    } catch (error) {
      if (mounted && !_isDisposed) {
        setState(() {
          _locationError = error.toString();
        });
      }
    } finally {
      if (mounted && !_isDisposed) {
        setState(() {
          _isLocationLoading = false;
        });
      }
    }
  }

  void _stopLocationTracking() {
    _locationService.stopTracking();

    if (!mounted) return;

    setState(() {
      _locationError = null;
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _locationService.dispose();
    controller.stopSensorForExit();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final emergency = controller.isEmergency;
        final countdown = controller.isCountingDown;

        return Scaffold(
          appBar: AppBar(
            title: const Text('PANEL DEL ANDINISTA'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: _exit,
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _statusBanner(emergency, countdown),
                  const SizedBox(height: 22),
                  _locationCard(),
                  const SizedBox(height: 22),
                  const Text(
                    'MONITOREO DE MOVIMIENTO',
                    style: TextStyle(
                      color: AppTheme.muted,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _sensorCard(),
                  const SizedBox(height: 20),
                  _simulationControls(),
                  const SizedBox(height: 20),
                  if (countdown) _countdownCard(),
                  if (emergency) _emergencyCard(),
                  const SizedBox(height: 20),
                  _safetyCard(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _locationCard() {
    final isTracking = _locationService.isTracking;

    final Color statusColor = _locationError != null
        ? AppTheme.danger
        : isTracking
        ? AppTheme.success
        : AppTheme.muted;

    final String statusText = _locationError != null
        ? 'ERROR DE UBICACIÓN'
        : _isLocationLoading
        ? 'OBTENIENDO UBICACIÓN...'
        : isTracking
        ? 'GPS ACTIVO'
        : 'GPS DETENIDO';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: AppTheme.primary, size: 27),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'UBICACIÓN DEL ANDINISTA',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              if (_isLocationLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(Icons.circle, color: statusColor, size: 12),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          if (_currentPosition != null) ...[
            _coordinateRow(
              'Latitud',
              _currentPosition!.latitude.toStringAsFixed(6),
            ),
            const SizedBox(height: 8),
            _coordinateRow(
              'Longitud',
              _currentPosition!.longitude.toStringAsFixed(6),
            ),
            const SizedBox(height: 8),
            _coordinateRow(
              'Precisión',
              '${_currentPosition!.accuracy.toStringAsFixed(1)} metros',
            ),
            const SizedBox(height: 8),
            _coordinateRow('Actualización', 'Cada 15 segundos'),
          ] else if (_isLocationLoading) ...[
            const Text(
              'Esperando la primera lectura del GPS...',
              style: TextStyle(color: AppTheme.muted),
            ),
          ] else if (_locationError != null) ...[
            Text(
              _locationError!,
              style: const TextStyle(color: AppTheme.danger, fontSize: 12),
            ),
          ] else ...[
            const Text(
              'La ubicación todavía no está disponible.',
              style: TextStyle(color: AppTheme.muted),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLocationLoading
                  ? null
                  : isTracking
                  ? _stopLocationTracking
                  : _startLocationTracking,
              icon: Icon(isTracking ? Icons.location_off : Icons.my_location),
              label: Text(isTracking ? 'DETENER GPS' : 'ACTIVAR GPS'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isTracking
                    ? AppTheme.danger
                    : AppTheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'La ubicación se actualiza mientras el seguimiento está activo.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _coordinateRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.muted, fontSize: 12),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _statusBanner(bool emergency, bool countdown) {
    final color = emergency
        ? AppTheme.danger
        : countdown
        ? AppTheme.accent
        : AppTheme.success;

    final label = emergency
        ? 'EMERGENCIA ACTIVA'
        : countdown
        ? 'POSIBLE CAÍDA DETECTADA'
        : 'MONITOREO ACTIVO';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.shield, color: color, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sensorCard() {
    final value = controller.acceleration;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Text(
            'ACELERACIÓN TOTAL',
            style: TextStyle(color: AppTheme.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Text(
            value.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: AppTheme.primary,
            ),
          ),
          const Text('m/s²', style: TextStyle(color: AppTheme.muted)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sensors, color: AppTheme.success),
              const SizedBox(width: 8),
              Text(
                controller.source,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'En reposo la lectura aproximada es 9.8 m/s².',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _simulationControls() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SIMULADOR DE SENSOR',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Modo simulado'),
            subtitle: Text(
              controller.isSimulated
                  ? 'Utilizando valores de prueba'
                  : 'Utilizando acelerómetro físico',
              style: const TextStyle(color: AppTheme.muted),
            ),
            activeThumbColor: AppTheme.primary,
            value: controller.isSimulated,
            onChanged: controller.isCountingDown || controller.isEmergency
                ? null
                : controller.setSimulationMode,
          ),
          const Divider(color: AppTheme.surfaceLight),
          const Text(
            'Variar lectura del sensor',
            style: TextStyle(color: AppTheme.muted),
          ),
          Slider(
            value: controller.simulatedReading.clamp(0, 35),
            min: 0,
            max: 35,
            divisions: 70,
            activeColor: AppTheme.primary,
            label: '${controller.simulatedReading.toStringAsFixed(1)} m/s²',
            onChanged:
                controller.isSimulated &&
                    !controller.isCountingDown &&
                    !controller.isEmergency
                ? controller.setSimulatedReading
                : null,
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed:
                  controller.isSimulated &&
                      !controller.isCountingDown &&
                      !controller.isEmergency
                  ? controller.simulateFall
                  : null,
              icon: const Icon(Icons.warning_amber_rounded),
              label: const Text('SIMULAR CAÍDA'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.danger,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _countdownCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accent),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppTheme.accent,
            size: 45,
          ),
          const SizedBox(height: 10),
          const Text(
            '¿ESTÁS BIEN?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          Text(
            '${controller.countdown}',
            style: const TextStyle(
              color: AppTheme.accent,
              fontSize: 55,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Text(
            'SEGUNDOS PARA CONFIRMAR',
            style: TextStyle(color: AppTheme.muted, fontSize: 11),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: controller.confirmSafe,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: Colors.white,
            ),
            child: const Text('ESTOY BIEN'),
          ),
        ],
      ),
    );
  }

  Widget _emergencyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.danger.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.danger),
      ),
      child: const Column(
        children: [
          Icon(Icons.sos, size: 55, color: AppTheme.danger),
          SizedBox(height: 10),
          Text(
            'ALERTA DE EMERGENCIA',
            style: TextStyle(
              color: AppTheme.danger,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'No se recibió confirmación. Se requiere asistencia.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _safetyCard() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.primary),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'El sistema monitorea la aceleración para detectar posibles caídas.',
                style: TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _exit() {
    _locationService.stopTracking();
    controller.stopSensorForExit();
    Navigator.pop(context);
  }
}
