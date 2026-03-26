import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';

abstract class EmergencyPlanRepository {
  Future<EmergencyPlan?> fetchFromRemote(String userId);
  Future<void> saveToRemote(String userId, EmergencyPlan plan);
  Future<EmergencyPlan?> loadFromLocal(String userId);
  Future<void> saveToLocal(String userId, EmergencyPlan plan);
  Future<void> debugPrintBox();
}

