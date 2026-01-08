/// Product Repository
/// Handles product API calls
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/product.dart';

/// Product repository provider
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(dioProvider));
});

/// Product Repository
class ProductRepository {
  final Dio _dio;

  ProductRepository(this._dio);

  /// Get all products with optional filters
  Future<List<Product>> getProducts({
    int? categoryId,
    bool? lowStockOnly,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (categoryId != null) queryParams['category'] = categoryId;
      if (lowStockOnly == true) queryParams['low_stock'] = 'true';
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      final response = await _dio.get(
        ApiConstants.products,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final results = response.data['results'] as List? ?? response.data as List;
        return results.map((json) => Product.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching products: $e');
      return [];
    }
  }

  /// Get product by ID
  Future<Product?> getProductById(int id) async {
    try {
      final response = await _dio.get('${ApiConstants.products}$id/');

      if (response.statusCode == 200) {
        return Product.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Check barcode
  Future<BarcodeCheckResult> checkBarcode(String barcode) async {
    try {
      final response = await _dio.post(
        ApiConstants.barcodeCheck,
        data: {'barcode': barcode},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['found'] == true) {
          return BarcodeCheckResult.found(Product.fromJson(data['product']));
        } else {
          return BarcodeCheckResult.notFound(barcode);
        }
      }
      return BarcodeCheckResult.error('Hata oluştu');
    } catch (e) {
      return BarcodeCheckResult.error('Bağlantı hatası');
    }
  }

  /// Create new product
  Future<Product?> createProduct({
    required String name,
    required String barcode,
    int? categoryId,
    int stock = 0,
    double price = 0.0,
    String? description,
    int minStockLevel = 10,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.products,
        data: {
          'name': name,
          'barcode': barcode,
          'category': categoryId,
          'stock': stock,
          'price': price.toString(),
          'description': description,
          'min_stock_level': minStockLevel,
        },
      );

      if (response.statusCode == 201) {
        return Product.fromJson(response.data);
      }
      return null;
    } catch (e) {
      print('Error creating product: $e');
      return null;
    }
  }

  /// Update product
  Future<Product?> updateProduct(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('${ApiConstants.products}$id/', data: data);

      if (response.statusCode == 200) {
        return Product.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Delete product
  Future<bool> deleteProduct(int id) async {
    try {
      final response = await _dio.delete('${ApiConstants.products}$id/');
      return response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  /// Get low stock products
  Future<List<Product>> getLowStockProducts() async {
    return getProducts(lowStockOnly: true);
  }
}

/// Barcode check result
class BarcodeCheckResult {
  final Product? product;
  final String? barcode;
  final String? error;
  final bool isFound;

  const BarcodeCheckResult._({
    this.product,
    this.barcode,
    this.error,
    required this.isFound,
  });

  const BarcodeCheckResult.found(Product product)
      : product = product,
        barcode = null,
        error = null,
        isFound = true;

  const BarcodeCheckResult.notFound(String barcode)
      : product = null,
        barcode = barcode,
        error = null,
        isFound = false;

  const BarcodeCheckResult.error(String message)
      : product = null,
        barcode = null,
        error = message,
        isFound = false;
}
