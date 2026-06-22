import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_plan_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EmergencyPlanRepositoryImpl implements EmergencyPlanRepository {
  final SupabaseClient? supabaseClient;
  static const String boxName = 'emergency_plan_box';

  EmergencyPlanRepositoryImpl({this.supabaseClient});


  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(boxName)) {
      return await Hive.openBox(boxName);
    }
    return Hive.box(boxName);
  }

  @override
  Future<EmergencyPlan?> fetchFromRemote(String userId) async {
    final client = supabaseClient;
    if (client == null) {
      debugPrint('DEBUG: Supabase Fetch - Client is NULL');
      return null;
    }

    try {
      debugPrint('DEBUG: Supabase Fetch - Start (User: $userId)');
      final response = await client
          .from('emergency_plans')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      debugPrint('DEBUG: Supabase Fetch - Response received: ${response != null}');

      if (response == null) return null;

      // Ensure keys are Strings and map snake_case to camelCase via fromJson
      final data = (response as Map).cast<String, dynamic>();
      final plan = EmergencyPlan.fromJson(data);
      debugPrint('DEBUG: Supabase Fetch - Success, Contacts: ${plan.contacts.length}');
      return plan;
    } catch (e) {
      debugPrint('DEBUG: Supabase Fetch Error: $e');
      return null;
    }
  }


  @override
  Future<void> saveToRemote(String userId, EmergencyPlan plan) async {
    final client = supabaseClient;
    if (client == null) throw Exception('Supabase client not ready');

    try {
      final data = plan.toJson();
      data['user_id'] = userId;
      data['updated_at'] = DateTime.now().toIso8601String();

      await client.from('emergency_plans').upsert(data);
      debugPrint('DEBUG: Supabase Save - Success (User: $userId)');
    } catch (e) {
      debugPrint('DEBUG: Supabase Save Error: $e');
      rethrow;
    }

  }



  @override
  Future<EmergencyPlan?> loadFromLocal(String userId) async {
    final box = await _getBox();
    final data = box.get(userId);
    
    debugPrint('DEBUG: Hive Load - User: $userId, Found Data: ${data != null}');
    
    if (data == null) return null;
    
    try {
      if (data is Map) {
        final normalized = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
        final plan = EmergencyPlan.fromJson(normalized);
        debugPrint('DEBUG: Hive Load Success - Contacts: ${plan.contacts.length}');
        return plan;
      }
    } catch (e) {
      debugPrint('DEBUG: Hive Load Error (Parsing): $e');
    }
    return null;
  }


  @override
  Future<void> saveToLocal(String userId, EmergencyPlan plan) async {
    final box = await _getBox();

    // to avoid Hive "unknown type" errors for nested Freezed objects
    final data = jsonDecode(jsonEncode(plan.toJson()));
    
    debugPrint('DEBUG: Hive Save - User: $userId, Contacts: ${plan.contacts.length}');
    
    await box.put(userId, data);
    
    // Immediate verification
    final verify = box.get(userId);
    debugPrint('DEBUG: Hive Verify Save - Found: ${verify != null}');
  }


  /// Utility to inspect the whole box
  @override
  Future<void> debugPrintBox() async {
    final box = await _getBox();
    debugPrint('DEBUG: === Hive Box Content [${box.name}] ===');
    for (var key in box.keys) {
      debugPrint('Key: $key, Value: ${box.get(key)}');
    }
    debugPrint('DEBUG: ==================================');
  }
}


