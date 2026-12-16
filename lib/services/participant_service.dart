import 'package:supabase_flutter/supabase_flutter.dart';

class ParticipantService {
  SupabaseClient get _supabase => Supabase.instance.client;

  static const String climberId = '11111111-1111-4111-8111-111111111111';

  static const String rescuerId = '22222222-2222-4222-8222-222222222222';

  Future<Map<String, dynamic>> getDemoParticipant({
    required String role,
  }) async {
    late final String participantId;

    switch (role) {
      case 'climber':
        participantId = climberId;
        break;
      case 'rescuer':
        participantId = rescuerId;
        break;
      default:
        throw ArgumentError('Rol no válido: $role');
    }

    final response = await _supabase
        .from('participants')
        .select('id, display_name, role')
        .eq('id', participantId)
        .eq('role', role)
        .single();

    return Map<String, dynamic>.from(response);
  }

  Future<Map<String, dynamic>> getClimber() {
    return getDemoParticipant(role: 'climber');
  }

  Future<Map<String, dynamic>> getRescuer() {
    return getDemoParticipant(role: 'rescuer');
  }
}
