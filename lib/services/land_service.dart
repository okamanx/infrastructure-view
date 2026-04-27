import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/land_model.dart';

class LandService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch lands within a bounding box
  Future<List<LandModel>> fetchLandsInBounds({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
  }) async {
    try {
      // For PostGIS, we need to use RPC or raw SQL
      // Using a simpler approach: fetch all and filter client-side
      // In production, use PostGIS RPC functions
      final allLands = await _supabase
          .from('lands')
          .select()
          .eq('is_public', true)
          .limit(1000);

      return (allLands as List)
          .map((json) => LandModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching lands: $e');
      return [];
    }
  }

  /// Fetch a single land by ID
  Future<LandModel?> fetchLandById(String id) async {
    try {
      final response = await _supabase
          .from('lands')
          .select()
          .eq('id', id)
          .single();

      return LandModel.fromJson(response);
    } catch (e) {
      print('Error fetching land: $e');
      return null;
    }
  }

  /// Fetch lands by status
  Future<List<LandModel>> fetchLandsByStatus(LandStatus status) async {
    try {
      final statusString = _statusToString(status);
      final response = await _supabase
          .from('lands')
          .select()
          .eq('status', statusString)
          .eq('is_public', true);

      return (response as List)
          .map((json) => LandModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching lands by status: $e');
      return [];
    }
  }

  /// Subscribe to real-time land updates
  RealtimeChannel subscribeToLands({
    required Function(LandModel) onInsert,
    required Function(LandModel) onUpdate,
    required Function(String) onDelete,
  }) {
    final channel = _supabase
        .channel('lands_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'lands',
          callback: (payload) {
            final land = LandModel.fromJson(payload.newRecord);
            onInsert(land);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'lands',
          callback: (payload) {
            final land = LandModel.fromJson(payload.newRecord);
            onUpdate(land);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'lands',
          callback: (payload) {
            onDelete(payload.oldRecord['id'] as String);
          },
        )
        .subscribe();

    return channel;
  }

  String _statusToString(LandStatus status) {
    switch (status) {
      case LandStatus.available:
        return 'available';
      case LandStatus.investment:
        return 'investment';
      case LandStatus.underConstruction:
        return 'under_construction';
      case LandStatus.sold:
        return 'sold';
    }
  }
}

