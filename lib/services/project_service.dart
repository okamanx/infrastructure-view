import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/project_model.dart';

class ProjectService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch project by land ID
  Future<ProjectModel?> fetchProjectByLandId(String landId) async {
    try {
      final response = await _supabase
          .from('projects')
          .select()
          .eq('land_id', landId)
          .maybeSingle();

      if (response == null) return null;
      return ProjectModel.fromJson(response);
    } catch (e) {
      print('Error fetching project: $e');
      return null;
    }
  }

  /// Fetch all active projects
  Future<List<ProjectModel>> fetchActiveProjects() async {
    try {
      final response = await _supabase
          .from('projects')
          .select()
          .neq('status', 'cancelled')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ProjectModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching projects: $e');
      return [];
    }
  }

  /// Create an investment
  Future<bool> createInvestment({
    required String projectId,
    required double amount,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      await _supabase.from('investments').insert({
        'project_id': projectId,
        'user_id': user.id,
        'amount': amount,
        'status': 'active',
      });

      // Update project's current investment
      await _supabase.rpc('increment_project_investment', params: {
        'project_id': projectId,
        'amount': amount,
      });

      return true;
    } catch (e) {
      print('Error creating investment: $e');
      return false;
    }
  }

  /// Fetch user's investments
  Future<List<Map<String, dynamic>>> fetchUserInvestments() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return [];
      }

      final response = await _supabase
          .from('investments')
          .select('''
            *,
            projects (
              id,
              name,
              roi_expected_percent,
              status,
              completion_percent
            )
          ''')
          .eq('user_id', user.id)
          .order('investment_date', ascending: false);

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error fetching investments: $e');
      return [];
    }
  }
}


