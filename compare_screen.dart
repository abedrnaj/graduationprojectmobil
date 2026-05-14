import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stones_provider.dart';
import '../localization/app_localization.dart';
import '../theme/app_theme.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('compare_stones')),
        actions: [
          Consumer<StonesProvider>(
            builder: (context, provider, _) {
              if (provider.compareList.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () => provider.clearCompareList(),
                  tooltip: context.tr('clear_all'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<StonesProvider>(
        builder: (context, stonesProvider, _) {
          if (stonesProvider.compareList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.compare_arrows,
                    size: 80,
                    color: Theme.of(context).primaryColor.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.tr('no_stones_compare'),
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('add_stones_compare_hint'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Header Row
                    Row(
                      children: [
                        _buildHeaderCell(context, context.tr('property'), isDarkMode, isHeader: true),
                        ...stonesProvider.compareList.map((stone) =>
                          _buildHeaderCell(context, stone.name, isDarkMode, isHeader: true)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Category Row
                    _buildCompareRow(
                      context,
                      context.tr('category'),
                      stonesProvider.compareList.map((s) => s.category).toList(),
                      isDarkMode,
                    ),
                    // Color Row
                    _buildCompareRow(
                      context,
                      context.tr('color'),
                      stonesProvider.compareList.map((s) => s.color).toList(),
                      isDarkMode,
                    ),
                    // Origin Row
                    _buildCompareRow(
                      context,
                      context.tr('origin'),
                      stonesProvider.compareList.map((s) => s.origin).toList(),
                      isDarkMode,
                    ),
                    // Usage Row
                    _buildCompareRow(
                      context,
                      context.tr('usage'),
                      stonesProvider.compareList.map((s) => s.usage).toList(),
                      isDarkMode,
                    ),
                    // Price Row
                    _buildCompareRow(
                      context,
                      context.tr('price'),
                      stonesProvider.compareList.map((s) => '\$${s.pricePerMeter.toStringAsFixed(2)}').toList(),
                      isDarkMode,
                    ),
                    const SizedBox(height: 20),
                    // Remove buttons
                    Row(
                      children: [
                        SizedBox(
                          width: 100,
                          child: Text(
                            context.tr('actions'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        ...stonesProvider.compareList.map((stone) => 
                          SizedBox(
                            width: 150,
                            child: TextButton.icon(
                              onPressed: () => stonesProvider.toggleCompare(stone),
                              icon: const Icon(Icons.remove_circle, color: Colors.red, size: 18),
                              label: Text(
                                context.tr('remove'),
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCell(BuildContext context, String text, bool isDarkMode, {bool isHeader = false}) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.darkGrey : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
        ),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildCompareRow(BuildContext context, String label, List<String> values, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: isDarkMode ? AppTheme.darkGrey.withOpacity(0.5) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          ...values.map((value) => 
            Container(
              width: 150,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: isDarkMode ? AppTheme.darkGrey : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.grey.withOpacity(0.3),
                ),
              ),
              child: Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

