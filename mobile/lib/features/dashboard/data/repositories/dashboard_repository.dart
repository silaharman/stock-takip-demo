/// Dashboard Repository
/// Handles dashboard API calls
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/dashboard_stats.dart';

/// Dashboard repository provider
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(dioProvider));
});

/// Dashboard Repository
class DashboardRepository {
  final Dio _dio;

  DashboardRepository(this._dio);

  /// Get dashboard statistics
  Future<DashboardStats?> getStats() async {
    try {
      final response = await _dio.get(ApiConstants.dashboardStats);

      if (response.statusCode == 200) {
        return DashboardStats.fromJson(response.data);
      }
      return null;
    } catch (e) {
      print('Error fetching dashboard stats: $e');
      return null;
    }
  }
}

/// Dashboard stats provider
final dashboardStatsProvider = FutureProvider<DashboardStats?>((ref) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.getStats();
});
