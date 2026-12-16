import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationService {
  Timer? _timer;
  bool _isTracking = false;
  bool _isFetching = false;

  bool get isTracking => _isTracking;

  Future<void> startTracking({
    required void Function(Position position) onPosition,
    required void Function(Object error) onError,
  }) async {
    if (_isTracking) return;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception(
        'El GPS está desactivado. Actívalo para compartir tu ubicación.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('No se concedió el permiso de ubicación.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'El permiso de ubicación está bloqueado. '
        'Actívalo desde los ajustes de la aplicación.',
      );
    }

    try {
      final initialPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      onPosition(initialPosition);

      _isTracking = true;

      _timer = Timer.periodic(const Duration(seconds: 15), (_) async {
        if (!_isTracking || _isFetching) return;

        _isFetching = true;

        try {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
            ),
          );

          if (_isTracking) {
            onPosition(position);
          }
        } catch (error) {
          onError(error);
        } finally {
          _isFetching = false;
        }
      });
    } catch (error) {
      _isTracking = false;
      rethrow;
    }
  }

  void stopTracking() {
    _isTracking = false;
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stopTracking();
  }
}
