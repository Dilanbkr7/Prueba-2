import 'package:supabase_flutter/supabase_flutter.dart';

import 'participant_service.dart';

class EmergencyService {
  SupabaseClient get _supabase => Supabase.instance.client;
  final ParticipantService _participantService = ParticipantService();

  /// Registra una nueva emergencia en Supabase.
  Future<Map<String, dynamic>> createEmergency({
    required String origin,
    required double acceleration,
  }) async {
    final participant = await _participantService.getClimber();

    final response = await _supabase
        .from('emergencies')
        .insert({
          'climber_id': participant['id'],
          'status': 'countdown',
          'origin': origin,
          'acceleration': acceleration,
        })
        .select()
        .single();

    return Map<String, dynamic>.from(response);
  }

  /// Actualiza el estado de una emergencia.
  Future<void> updateEmergencyStatus({
    required String emergencyId,
    required String status,
  }) async {
    const validStatuses = {'countdown', 'emergency', 'resolved'};

    if (!validStatuses.contains(status)) {
      throw ArgumentError('Estado de emergencia no válido: $status');
    }

    await _supabase
        .from('emergencies')
        .update({
          'status': status,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', emergencyId);
  }

  /// Obtiene la emergencia activa más reciente del andinista.
  Future<Map<String, dynamic>?> getActiveEmergency() async {
    final participant = await _participantService.getClimber();

    final response = await _supabase
        .from('emergencies')
        .select()
        .eq('climber_id', participant['id'])
        .inFilter('status', ['countdown', 'emergency'])
        .order('created_at', ascending: false)
        .limit(1);

    if (response.isEmpty) {
      return null;
    }

    return Map<String, dynamic>.from(response.first);
  }

  /// Escucha en tiempo real las emergencias del andinista.
  Stream<List<Map<String, dynamic>>> watchEmergencies() async* {
    final participant = await _participantService.getClimber();

    yield* _supabase
        .from('emergencies')
        .stream(primaryKey: ['id'])
        .eq('climber_id', participant['id'])
        .map(
          (rows) => rows.map((row) => Map<String, dynamic>.from(row)).toList(),
        );
  }
}
