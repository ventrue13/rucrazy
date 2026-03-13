import 'package:flutter/foundation.dart';
import 'auth.dart';

class BottleService {
  /// Fetch the list of bottles published by the current user.
  static Future<List<Map<String, dynamic>>> fetchMyPublishedBottles() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      final response = await supabase
          .from('drift_bottles')
          .select()
          .eq('sender_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint("fetchMyPublishedBottles failed: $e");
      return [];
    }
  }

  /// Fetch the list of bottles picked up by the current user.
  static Future<List<Map<String, dynamic>>> fetchMyPickedBottles() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      final response = await supabase
          .from('drift_bottles')
          .select()
          .eq('picked_by', userId)
          .order('picked_at', ascending: false);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint("fetchMyPickedBottles failed: $e");
      return [];
    }
  }

  /// Get the total number of bottles in the sea.
  static Future<int> getTotalBottleCount() async {
    try {
      final response = await supabase
          .from('drift_bottles')
          .select('id')
          .count();
      return response.count;
    } catch (e) {
      debugPrint("getTotalBottleCount failed: $e");
      return 0;
    }
  }

  /// Attempt to fish a bottle from the sea.
  static Future<Map<String, dynamic>?> fishBottle() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      // Find floating bottles not sent by the user
      final response = await supabase
          .from('drift_bottles')
          .select()
          .eq('status', 'floating')
          .neq('sender_id', userId)
          .limit(15);

      final List bottles = response as List;
      if (bottles.isEmpty) return null;

      // Pick one randomly from the candidates
      final List<Map<String, dynamic>> candidates =
          List<Map<String, dynamic>>.from(bottles);
      final selected =
          candidates[(candidates.length > 1)
              ? (DateTime.now().millisecond % candidates.length)
              : 0];

      // Update the bottle status to picked
      await supabase
          .from('drift_bottles')
          .update({
            'status': 'picked',
            'picked_by': userId,
            'picked_at': DateTime.now().toIso8601String(),
          })
          .eq('id', selected['id']);

      return selected;
    } catch (e) {
      debugPrint("fishBottle failed: $e");
      return null;
    }
  }

  /// Throw a new bottle into the sea.
  static Future<bool> throwBottle(String content) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null || content.trim().isEmpty) return false;

    try {
      await supabase.from('drift_bottles').insert({
        'sender_id': userId,
        'content': content.trim(),
        'status': 'floating',
      });
      return true;
    } catch (e) {
      debugPrint("throwBottle failed: $e");
      return false;
    }
  }
}
