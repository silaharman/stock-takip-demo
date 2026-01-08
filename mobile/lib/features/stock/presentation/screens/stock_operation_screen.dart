/// Stock Operation Screen
/// Perform stock IN/OUT operations
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../products/data/repositories/product_repository.dart';
import '../../../products/presentation/providers/product_provider.dart';
import '../../../dashboard/data/repositories/dashboard_repository.dart';
import '../../data/repositories/stock_repository.dart';

class StockOperationScreen extends ConsumerStatefulWidget {
  final String barcode;

  const StockOperationScreen({super.key, required this.barcode});

  @override
  ConsumerState<StockOperationScreen> createState() => _StockOperationScreenState();
}

class _StockOperationScreenState extends ConsumerState<StockOperationScreen> {
  final _quantityController = TextEditingController(text: '1');
  final _notesController = TextEditingController();
  String _selectedAction = 'IN';
  bool _isLoading = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    if (quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli bir miktar girin')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final repository = ref.read(stockRepositoryProvider);
    final result = await repository.performOperation(
      barcode: widget.barcode,
      action: _selectedAction,
      quantity: quantity,
      notes: _notesController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (result.isSuccess && mounted) {
      // Refresh data
      ref.refresh(productsProvider);
      ref.refresh(dashboardStatsProvider);
      ref.refresh(stockLogsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppTheme.successColor,
        ),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(barcodeCheckProvider(widget.barcode));
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok İşlemi'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Hata: $error')),
        data: (result) {
          if (!result.isFound || result.product == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: colorScheme.error),
                  const SizedBox(height: 16),
                  const Text('Ürün bulunamadı'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.pop(),
                    child: const Text('Geri Dön'),
                  ),
                ],
              ),
            );
          }

          final product = result.product!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Product info card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.inventory_2,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                product.barcode,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: colorScheme.outline,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Mevcut Stok',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              '${product.stock}',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: product.isLowStock
                                        ? AppTheme.lowStockColor
                                        : colorScheme.primary,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Operation type selection
                Text(
                  'İşlem Tipi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _OperationTypeCard(
                        title: AppStrings.stockIn,
                        subtitle: 'Stok artır',
                        icon: Icons.add_circle,
                        color: AppTheme.stockInColor,
                        isSelected: _selectedAction == 'IN',
                        onTap: () => setState(() => _selectedAction = 'IN'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _OperationTypeCard(
                        title: AppStrings.stockOut,
                        subtitle: 'Stok azalt',
                        icon: Icons.remove_circle,
                        color: AppTheme.stockOutColor,
                        isSelected: _selectedAction == 'OUT',
                        onTap: product.stock > 0
                            ? () => setState(() => _selectedAction = 'OUT')
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Quantity input
                Text(
                  AppStrings.quantity,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    IconButton.filled(
                      onPressed: () {
                        final current = int.tryParse(_quantityController.text) ?? 1;
                        if (current > 1) {
                          _quantityController.text = '${current - 1}';
                        }
                      },
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton.filled(
                      onPressed: () {
                        final current = int.tryParse(_quantityController.text) ?? 0;
                        _quantityController.text = '${current + 1}';
                      },
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),

                // Warning for OUT operation
                if (_selectedAction == 'OUT') ...[
                  const SizedBox(height: 8),
                  Text(
                    'Maksimum: ${product.stock}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),

                // Notes
                Text(
                  '${AppStrings.notes} (Opsiyonel)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'İşlem notu ekleyin...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 32),

                // Submit button
                FilledButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _selectedAction == 'IN'
                        ? AppTheme.stockInColor
                        : AppTheme.stockOutColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _selectedAction == 'IN'
                              ? 'Stok Girişi Yap'
                              : 'Stok Çıkışı Yap',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OperationTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback? onTap;

  const _OperationTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: Card(
        color: isSelected ? color.withOpacity(0.1) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isSelected
              ? BorderSide(color: color, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(icon, size: 40, color: color),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
