/// Stock Repository
/// Handles stock operations API calls
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../dashboard/domain/entities/dashboard_stats.dart';

/// Stock repository provider
final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return StockRepository(ref.watch(dioProvider));
});

/// Stock Repository
class StockRepository {
  final Dio _dio;

  StockRepository(this._dio);

  /// Perform stock IN/OUT operation
  Future<StockOperationResult> performOperation({
    required String barcode,
    required String action, // 'IN' or 'OUT'
    required int quantity,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.stockOperation,
        data: {
          'barcode': barcode,
          'action': action,
          'quantity': quantity,
          'notes': notes ?? '',
        },
      );

      if (response.statusCode == 200) {
        return StockOperationResult.success(
          response.data['message'] as String? ?? 'İşlem başarılı',
        );
      }
      return const StockOperationResult.failure('İşlem başarısız');
    } on DioException catch (e) {
      final errors = e.response?.data;
      String message = 'İşlem başarısız';
      if (errors is Map) {
        if (errors.containsKey('quantity')) {
          message = errors['quantity'].toString();
        } else if (errors.containsKey('barcode')) {
          message = errors['barcode'].toString();
        } else {
          message = errors.values.first?.toString() ?? message;
        }
      }
      return StockOperationResult.failure(message);
    } catch (e) {
      return StockOperationResult.failure('Bağlantı hatası');
    }
  }

  /// Get stock logs with optional filters
  Future<List<StockLogSummary>> getLogs({
    int? productId,
    String? action,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (productId != null) queryParams['product'] = productId;
      if (action != null) queryParams['action'] = action;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final response = await _dio.get(
        ApiConstants.stockLogs,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final results = response.data['results'] as List? ?? response.data as List;
        return results.map((json) => StockLogSummary.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching stock logs: $e');
      return [];
    }
  }
}

/// Stock operation result
class StockOperationResult {
  final bool isSuccess;
  final String message;

  const StockOperationResult._({required this.isSuccess, required this.message});

  const StockOperationResult.success(String message)
      : isSuccess = true,
        message = message;

  const StockOperationResult.failure(String message)
      : isSuccess = false,
        message = message;
}

/// Stock logs provider
final stockLogsProvider = FutureProvider<List<StockLogSummary>>((ref) async {
  final repository = ref.watch(stockRepositoryProvider);
  return repository.getLogs();
});

/// Filtered stock logs provider
final filteredStockLogsProvider = FutureProvider.family<List<StockLogSummary>, StockLogFilter>((ref, filter) async {
  final repository = ref.watch(stockRepositoryProvider);
  return repository.getLogs(
    productId: filter.productId,
    action: filter.action,
    startDate: filter.startDate,
    endDate: filter.endDate,
  );
});

/// Filter class for stock logs
class StockLogFilter {
  final int? productId;
  final String? action;
  final String? startDate;
  final String? endDate;

  const StockLogFilter({
    this.productId,
    this.action,
    this.startDate,
    this.endDate,
  });
}
