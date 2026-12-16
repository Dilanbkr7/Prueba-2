import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

class SensorService {
  StreamSubscription<AccelerometerEvent>? _subscription;

  bool get isRunning => _subscription != null;

  void start({
    required void Function(double magnitude) onReading,
    required void Function(double magnitude) onPossibleFall,
    required void Function(Object error) onSensorError,
  }) {
    stop();

    bool freeFallDetected = false;
    DateTime? freeFallTime;

    try {
      _subscription =
          accelerometerEventStream(
            samplingPeriod: SensorInterval.normalInterval,
          ).listen(
            (event) {
              final magnitude = math.sqrt(
                event.x * event.x + event.y * event.y + event.z * event.z,
              );

              onReading(magnitude);

              final now = DateTime.now();

              // Detecta una posible fase de caida libre.
              if (magnitude < 2.5) {
                freeFallDetected = true;
                freeFallTime = now;
              }

              // Detecta un impacto despues de la caida libre.
              if (freeFallDetected &&
                  freeFallTime != null &&
                  now.difference(freeFallTime!).inMilliseconds < 2000 &&
                  magnitude > 22) {
                freeFallDetected = false;
                freeFallTime = null;
                onPossibleFall(magnitude);
              }

              // Descarta detecciones demasiado antiguas.
              if (freeFallTime != null &&
                  now.difference(freeFallTime!).inMilliseconds >= 2000) {
                freeFallDetected = false;
                freeFallTime = null;
              }
            },
            onError: (Object error) {
              onSensorError(error);
            },
            onDone: () {
              onSensorError(
                StateError('El flujo del acelerometro se ha detenido.'),
              );
            },
            cancelOnError: false,
          );
    } catch (error) {
      onSensorError(error);
    }
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }

  void dispose() {
    stop();
  }
}
