/// Stock Logs Screen
/// Displays stock movement history
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/repositories/stock_repository.dart';

class StockLogsScreen extends ConsumerStatefulWidget {
  const StockLogsScreen({super.key});

  @override
  ConsumerState<StockLogsScreen> createState() => _StockLogsScreenState();
}

class _StockLogsScreenState extends ConsumerState<StockLogsScreen> {
  String? _selectedAction;

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(stockLogsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok Hareketleri'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(stockLogsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Tümü'),
                  selected: _selectedAction == null,
                  onSelected: (_) => setState(() => _selectedAction = null),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Girişler'),
                  selected: _selectedAction == 'IN',
                  onSelected: (_) => setState(() => _selectedAction = 'IN'),
                  avatar: const Icon(Icons.add, size: 18),
                  selectedColor: AppTheme.stockInColor.withOpacity(0.2),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Çıkışlar'),
                  selected: _selectedAction == 'OUT',
                  onSelected: (_) => setState(() => _selectedAction = 'OUT'),
                  avatar: const Icon(Icons.remove, size: 18),
                  selectedColor: AppTheme.stockOutColor.withOpacity(0.2),
                ),
              ],
            ),
          ),

          // Logs list
          Expanded(
            child: logsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                    const SizedBox(height: 16),
                    const Text('Veriler yüklenemedi'),
                    TextButton(
                      onPressed: () => ref.refresh(stockLogsProvider),
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
              data: (logs) {
                // Apply local filter
                final filteredLogs = _selectedAction == null
                    ? logs
                    : logs.where((log) => log.action == _selectedAction).toList();

                if (filteredLogs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 64, color: colorScheme.outline),
                        const SizedBox(height: 16),
                        Text(
                          'İşlem bulunamadı',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.refresh(stockLogsProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredLogs.length,
                    itemBuilder: (context, index) {
                      final log = filteredLogs[index];
                      return _LogCard(log: log);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final dynamic log;

  const _LogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    final isIn = log.action == 'IN';
    final color = isIn ? AppTheme.stockInColor : AppTheme.stockOutColor;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Action icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isIn ? Icons.add_circle : Icons.remove_circle,
                color: color,
              ),
            ),
            const SizedBox(width: 16),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.productName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: colorScheme.outline,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('dd.MM.yyyy HH:mm').format(log.timestamp),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                      ),
                    ],
                  ),
                  if (log.userName != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 14,
                          color: colorScheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          log.userName!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.outline,
                              ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Quantity
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${isIn ? '+' : '-'}${log.quantity}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  log.actionDisplay,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
