// lib/services/storage_plan_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/storage_plan_model.dart';

class StoragePlanService {
  final SupabaseClient _supabase;

  StoragePlanService(this._supabase);

  // ============================================
  // GET ALL PLANS
  // ============================================

  Future<List<StoragePlanModel>> getAllPlans() async {
    try {
      print('📦 Fetching storage plans from Supabase...');

      final response = await _supabase
          .from('storage_plans')
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);

      final plans = (response as List)
          .map((json) => StoragePlanModel.fromJson(json))
          .toList();

      print('✅ Loaded ${plans.length} storage plans');
      return plans;
    } catch (e) {
      print('❌ Error loading storage plans: $e');
      rethrow;
    }
  }

  // ============================================
  // GET FREE PLAN
  // ============================================

  Future<StoragePlanModel?> getFreePlan() async {
    try {
      final response = await _supabase
          .from('storage_plans')
          .select()
          .eq('is_free', true)
          .eq('is_active', true)
          .maybeSingle();

      if (response == null) return null;

      return StoragePlanModel.fromJson(response);
    } catch (e) {
      print('❌ Error loading free plan: $e');
      return null;
    }
  }

  // ============================================
  // GET PLAN BY ID
  // ============================================

  Future<StoragePlanModel?> getPlanById(String planId) async {
    try {
      final response = await _supabase
          .from('storage_plans')
          .select()
          .eq('id', planId)
          .single();

      return StoragePlanModel.fromJson(response);
    } catch (e) {
      print('❌ Error loading plan: $e');
      return null;
    }
  }

  // ============================================
  // GET PLAN BY STORAGE SIZE
  // ============================================

  Future<StoragePlanModel?> getPlanByStorageSize(int storageGb) async {
    try {
      final response = await _supabase
          .from('storage_plans')
          .select()
          .eq('storage_gb', storageGb)
          .eq('is_active', true)
          .maybeSingle();

      if (response == null) return null;

      return StoragePlanModel.fromJson(response);
    } catch (e) {
      print('❌ Error loading plan by storage: $e');
      return null;
    }
  }

  // ============================================
  // GET LOCKER CURRENT PLAN
  // ============================================

  Future<StoragePlanModel?> getLockerCurrentPlan(String lockerId) async {
    try {
      print('🔍 Getting current plan for locker: $lockerId');

      final response = await _supabase.rpc(
        'get_locker_current_plan',
        params: {'p_locker_id': lockerId},
      );

      if (response == null || response.isEmpty) {
        print('⚠️ No plan found for locker');
        return null;
      }

      final data = response[0];

      // Build plan model from function result
      return StoragePlanModel(
        id: data['plan_id'] ?? '',
        planCode: data['plan_code'] ?? '',
        name: data['plan_name'] ?? 'Unknown',
        storageCapacityGb: data['current_capacity'] ?? 0,
        priceMonthly: (data['price_monthly'] ?? 0).toDouble(),
      );
    } catch (e) {
      print('❌ Error getting locker current plan: $e');
      return null;
    }
  }

  // ============================================
  // UPGRADE LOCKER STORAGE
  // ============================================

  Future<Map<String, dynamic>> upgradeLockerStorage({
    required String lockerId,
    required int newCapacityGb,
    String? planId,
    String? paymentProvider,
    String? transactionId,
    double? amountPaid,
  }) async {
    try {
      print('🔄 Upgrading locker storage...');
      print('   Locker ID: $lockerId');
      print('   New Capacity: $newCapacityGb GB');

      final response = await _supabase.rpc(
        'upgrade_locker_storage',
        params: {
          'p_locker_id': lockerId,
          'p_new_capacity_gb': newCapacityGb,
          'p_plan_id': planId,
          'p_payment_provider': paymentProvider,
          'p_transaction_id': transactionId,
          'p_amount_paid': amountPaid,
        },
      );

      if (response == null || response.isEmpty) {
        throw Exception('No response from upgrade function');
      }

      final result = response[0];

      if (result['success'] == true) {
        print('✅ Storage upgraded successfully');
        print('   ${result['message']}');
      } else {
        print('❌ Upgrade failed: ${result['message']}');
      }

      return result;
    } catch (e) {
      print('❌ Error upgrading storage: $e');
      rethrow;
    }
  }

  // ============================================
  // GET UPGRADE HISTORY
  // ============================================

  Future<List<Map<String, dynamic>>> getUpgradeHistory(
      String lockerId,
      ) async {
    try {
      final response = await _supabase
          .from('payment_history')
          .select()
          .eq('locker_id', lockerId)
          .order('completed_at', ascending: false)
          .limit(20);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error loading upgrade history: $e');
      return [];
    }
  }

  // ============================================
  // CHECK IF UPGRADE AVAILABLE
  // ============================================

  Future<bool> isUpgradeAvailable(String lockerId, int targetStorageGb) async {
    try {
      // Get current locker
      final locker = await _supabase
          .from('lockers')
          .select('capacity_gb')
          .eq('id', lockerId)
          .single();

      final currentCapacity = locker['capacity_gb'] as int;

      // Can only upgrade to higher capacity
      return targetStorageGb > currentCapacity;
    } catch (e) {
      print('❌ Error checking upgrade availability: $e');
      return false;
    }
  }
}