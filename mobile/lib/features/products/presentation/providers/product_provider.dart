/// Products Provider
/// State management for products
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/product_repository.dart';
import '../../domain/entities/product.dart';

/// Products list provider
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getProducts();
});

/// Low stock products provider
final lowStockProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getLowStockProducts();
});

/// Product detail provider
final productDetailProvider = FutureProvider.family<Product?, int>((ref, id) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getProductById(id);
});

/// Search products provider
final productSearchProvider = StateProvider<String>((ref) => '');

/// Filtered products provider
final filteredProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  final search = ref.watch(productSearchProvider);
  return repository.getProducts(search: search.isEmpty ? null : search);
});

/// Barcode check provider
final barcodeCheckProvider = FutureProvider.family<BarcodeCheckResult, String>((ref, barcode) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.checkBarcode(barcode);
});
