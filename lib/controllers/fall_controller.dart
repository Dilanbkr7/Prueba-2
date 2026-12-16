import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/sensor_service.dart';
import '../services/emergency_service.dart';

enum FallStatus { normal, countdown, emergency }

class FallController extends ChangeNotifier {
  final SensorService _sensorService = SensorService();
  final EmergencyService _emergencyService = EmergencyService();

  bool isSimulated = true;
  double acceleration = 9.8;
  double simulatedReading = 9.8;

  FallStatus status = FallStatus.normal;
  int countdown = 20;

  bool sensorError = false;

  Timer? _countdownTimer;
  Timer? _simulationTimer;

  String? emergencyId;
  String? emergencySyncError;

  String _remoteStatus = 'countdown';
  int _emergencyGeneration = 0;

  final List<String> events = [];

  bool get isEmergency => status == FallStatus.emergency;
  bool get isCountingDown => status == FallStatus.countdown;

  String get source => isSimulated ? 'SIMULADO' : 'SENSOR REAL';

  void setSimulationMode(bool value) {
    if (isEmergency || isCountingDown) return;

    _simulationTimer?.cancel();
    _simulationTimer = null;

    isSimulated = value;
    sensorError = false;

    if (isSimulated) {
      _sensorService.stop();
      acceleration = simulatedReading;
    } else {
      startRealSensor();
    }

    notifyListeners();
  }

  void setSimulatedReading(double value) {
    if (value < 0) return;

    simulatedReading = value;

    if (isSimulated) {
      acceleration = value;
      notifyListeners();
    }
  }

  void startRealSensor() {
    if (isSimulated || status != FallStatus.normal) return;

    sensorError = false;

    _sensorService.start(
      onReading: (value) {
        if (isSimulated || status == FallStatus.emergency) return;

        acceleration = value;

        if (sensorError) {
          sensorError = false;
        }

        notifyListeners();
      },
      onPossibleFall: (value) {
        if (!isSimulated && status == FallStatus.normal) {
          triggerFall('Sensor real', value);
        }
      },
      onSensorError: (error) {
        if (isSimulated) return;

        sensorError = true;
        debugPrint('Error del acelerometro: $error');
        notifyListeners();
      },
    );
  }

  void stopSensorForExit() {
    _simulationTimer?.cancel();
    _simulationTimer = null;

    _sensorService.stop();
  }

  void simulateFall() {
    if (!isSimulated || status != FallStatus.normal) return;

    _simulationTimer?.cancel();

    acceleration = 0.5;
    notifyListeners();

    _simulationTimer = Timer(const Duration(milliseconds: 500), () {
      _simulationTimer = null;

      if (isSimulated && status == FallStatus.normal) {
        acceleration = 28.5;
        notifyListeners();

        triggerFall('Simulador', 28.5);
      }
    });
  }

  void triggerFall(String origin, double value) {
    if (status != FallStatus.normal) return;

    _simulationTimer?.cancel();
    _simulationTimer = null;

    final generation = ++_emergencyGeneration;

    emergencyId = null;
    emergencySyncError = null;
    _remoteStatus = 'countdown';

    status = FallStatus.countdown;
    countdown = 20;

    events.insert(
      0,
      'POSIBLE CAIDA detectada por $origin '
      '(magnitud: ${value.toStringAsFixed(1)})',
    );

    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (status != FallStatus.countdown) {
        timer.cancel();
        _countdownTimer = null;
        return;
      }

      countdown--;

      if (countdown <= 0) {
        countdown = 0;
        timer.cancel();
        _countdownTimer = null;

        status = FallStatus.emergency;
        _remoteStatus = 'emergency';

        events.insert(0, 'EMERGENCIA: Sin respuesta del andinista');

        _syncEmergencyStatus();
      }

      notifyListeners();
    });

    notifyListeners();

    _createRemoteEmergency(
      generation: generation,
      origin: origin,
      value: value,
    );
  }

  Future<void> _createRemoteEmergency({
    required int generation,
    required String origin,
    required double value,
  }) async {
    try {
      final emergency = await _emergencyService.createEmergency(
        origin: origin,
        acceleration: value,
      );

      if (generation != _emergencyGeneration) {
        return;
      }

      emergencyId = emergency['id'].toString();
      emergencySyncError = null;

      // Sincroniza el estado actual, incluso si el andinista
      // ya confirmó que estaba bien durante la operación.
      await _syncEmergencyStatus();
    } catch (error) {
      if (generation != _emergencyGeneration) return;

      emergencySyncError = error.toString();
      debugPrint('Error al registrar emergencia: $error');
      notifyListeners();
    }
  }

  Future<void> _syncEmergencyStatus() async {
    final id = emergencyId;

    if (id == null) return;

    try {
      await _emergencyService.updateEmergencyStatus(
        emergencyId: id,
        status: _remoteStatus,
      );

      emergencySyncError = null;
      notifyListeners();
    } catch (error) {
      emergencySyncError = error.toString();
      debugPrint('Error al sincronizar emergencia: $error');
      notifyListeners();
    }
  }

  void confirmSafe() {
    if (!isCountingDown) return;

    _cancelCountdown();

    status = FallStatus.normal;
    countdown = 20;
    _remoteStatus = 'resolved';

    events.insert(0, 'El andinista confirmo que esta bien.');

    unawaited(_syncEmergencyStatus());

    notifyListeners();
  }

  void resetEmergency() {
    if (!isEmergency) return;

    _cancelCountdown();

    status = FallStatus.normal;
    countdown = 20;
    acceleration = isSimulated ? simulatedReading : 9.8;
    _remoteStatus = 'resolved';

    events.insert(0, 'Alerta restablecida por el rescatista.');

    unawaited(_syncEmergencyStatus());

    notifyListeners();
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  @override
  void dispose() {
    _cancelCountdown();

    _simulationTimer?.cancel();
    _simulationTimer = null;

    _sensorService.dispose();

    super.dispose();
  }
}
