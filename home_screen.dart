import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../providers/stones_provider.dart';
import '../providers/theme_provider.dart';
import '../localization/app_localization.dart';
import '../localization/app_localizations.dart';
import '../widgets/stone_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/language_menu.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _searchController;
  bool _isDeleteMode = false;
  final Set<String> _selectedForDeletion = {};

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  void _toggleDeleteMode(BuildContext context, StonesProvider provider) {
    setState(() {
      _isDeleteMode = !_isDeleteMode;
      if (!_isDeleteMode) {
        _selectedForDeletion.clear();
      }
    });
  }
  
  void _showExportDialog(BuildContext context, StonesProvider provider) {
    final exportedData = provider.exportData();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('export_data')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr('data_exported'),
                style: const TextStyle(color: Colors.green),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                constraints: const BoxConstraints(maxHeight: 200),
                child: SingleChildScrollView(
                  child: SelectableText(
                    exportedData,
                    style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('cancel')),
          ),
        ],
      ),
    );
  }
  
  void _showImportDialog(BuildContext context, StonesProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('import_data')),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: 'Paste JSON data here...',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final success = await provider.importData(controller.text);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? context.tr('data_imported') : context.tr('import_failed'),
                    ),
                  ),
                );
              }
            },
            child: Text(context.tr('import_data')),
          ),
        ],
      ),
    );
  }
  
  void _showPriceFilterDialog(BuildContext context, StonesProvider provider) {
    double minPrice = provider.minPrice.clamp(0.0, 1000.0);
    double maxPrice = provider.maxPrice.clamp(0.0, 1000.0);
    
    if (minPrice > maxPrice) {
      minPrice = maxPrice;
    }
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.tr('price_range')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${context.tr('min_price')}: \$${minPrice.toStringAsFixed(0)}'),
              Slider(
                value: minPrice,
                min: 0,
                max: 1000,
                divisions: 100,
                onChanged: (value) {
                  setDialogState(() {
                    minPrice = value;
                    if (minPrice > maxPrice) maxPrice = minPrice;
                  });
                },
              ),
              const SizedBox(height: 16),
              Text('${context.tr('max_price')}: \$${maxPrice.toStringAsFixed(0)}'),
              Slider(
                value: maxPrice,
                min: 0,
                max: 1000,
                divisions: 100,
                onChanged: (value) {
                  setDialogState(() {
                    maxPrice = value;
                    if (maxPrice < minPrice) minPrice = maxPrice;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                provider.setPriceRange(0, 1000);
                Navigator.pop(ctx);
              },
              child: Text(context.tr('clear_filter')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                provider.setPriceRange(minPrice, maxPrice);
                Navigator.pop(ctx);
              },
              child: Text(context.tr('apply_filter')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.diamond, color: Theme.of(context).primaryColor, size: 20),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                AppLocalizations.of(context)!.tr('stoneart_title'),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        actions: [
          Consumer<StonesProvider>(
            builder: (context, provider, _) {
              final compareCount = provider.compareList.length;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.compare_arrows),
                    onPressed: () => Navigator.pushNamed(context, '/compare'),
                    tooltip: context.tr('compare'),
                  ),
                  if (compareCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '$compareCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                onPressed: () => themeProvider.toggleTheme(),
              );
            },
          ),
          const LanguageMenu(),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.pushNamed(context, '/favorites'),
          ),
          Consumer<StonesProvider>(
            builder: (context, stonesProvider, _) {
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'export') {
                    _showExportDialog(context, stonesProvider);
                  } else if (value == 'import') {
                    _showImportDialog(context, stonesProvider);
                  } else if (value == 'price_filter') {
                    _showPriceFilterDialog(context, stonesProvider);
                  } else if (value == 'delete_mode') {
                    _toggleDeleteMode(context, stonesProvider);
                  } else if (value == 'suppliers') {
                    Navigator.pushNamed(context, '/suppliers');
                  } else if (value == 'projects') {
                    Navigator.pushNamed(context, '/projects');
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'suppliers',
                    child: Row(
                      children: [
                        const Icon(Icons.store),
                        const SizedBox(width: 8),
                        Text(context.tr('suppliers')),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'projects',
                    child: Row(
                      children: [
                        const Icon(Icons.folder_special),
                        const SizedBox(width: 8),
                        Text(context.tr('projects')),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'price_filter',
                    child: Row(
                      children: [
                        const Icon(Icons.filter_alt),
                        const SizedBox(width: 8),
                        Text(context.tr('price_range')),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'export',
                    child: Row(
                      children: [
                        const Icon(Icons.upload),
                        const SizedBox(width: 8),
                        Text(context.tr('export_data')),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'import',
                    child: Row(
                      children: [
                        const Icon(Icons.download),
                        const SizedBox(width: 8),
                        Text(context.tr('import_data')),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'delete_mode',
                    child: Row(
                      children: [
                        const Icon(Icons.delete_sweep, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          context.tr('delete_selected'),
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<StonesProvider>(
        builder: (context, stonesProvider, _) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('premium_stones'),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? AppTheme.primaryGold : AppTheme.darkText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDashboard(context, stonesProvider),
                      const SizedBox(height: 20),
                      // Popular Stones Section
                      if (stonesProvider.mostViewedStones.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.local_fire_department, color: Colors.orange, size: 24),
                                const SizedBox(width: 8),
                                Text(
                                  context.tr('popular_stones'),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode ? Colors.white : AppTheme.darkText,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () {
                                // Sort by most viewed
                                stonesProvider.setSortBy('Rating');
                              },
                              child: Text(
                                context.tr('see_all'),
                                style: TextStyle(color: Theme.of(context).primaryColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 180,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: stonesProvider.mostViewedStones.length,
                            itemBuilder: (context, index) {
                              final stone = stonesProvider.mostViewedStones[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/stone-details',
                                    arguments: stone,
                                  );
                                },
                                child: Container(
                                  width: 140,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: isDarkMode ? AppTheme.darkGrey : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: Colors.orange.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                        child: Stack(
                                          children: [
                                            Container(
                                              height: 100,
                                              width: double.infinity,
                                              color: Colors.grey[300],
                                              child: stone.imageUrl.isNotEmpty
                                                  ? Image.network(
                                                      stone.imageUrl,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 40),
                                                    )
                                                  : const Icon(Icons.image, size: 40),
                                            ),
                                            Positioned(
                                              top: 8,
                                              right: 8,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.orange,
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Icon(Icons.visibility, size: 12, color: Colors.white),
                                                    const SizedBox(width: 2),
                                                    Text(
                                                      '${stone.viewCount}',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              stone.name,
                                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '\$${stone.pricePerMeter.toStringAsFixed(0)}/m²',
                                              style: TextStyle(
                                                color: Theme.of(context).primaryColor,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          stonesProvider.setSearchQuery(value);
                        },
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        decoration: InputDecoration(
                          hintText: context.tr('search_stones'),
                          hintStyle: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Theme.of(context).primaryColor,
                          ),
                          filled: true,
                          fillColor: isDarkMode
                              ? AppTheme.darkGrey
                              : AppTheme.lightGrey,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        context.tr('categories'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : AppTheme.darkText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ...stonesProvider.categories.map((category) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: CategoryChip(
                                  label: context.trCategory(category),
                                  isSelected: stonesProvider.selectedCategory == category,
                                  onTap: () {
                                    stonesProvider.setSelectedCategory(category);
                                    _searchController.clear();
                                  },
                                ),
                              );
                            }),
                            GestureDetector(
                              onTap: () => _showAddCategoryDialog(context, stonesProvider),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppTheme.primaryGold, width: 2),
                                  borderRadius: BorderRadius.circular(20),
                                  color: AppTheme.primaryGold.withOpacity(0.1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.add, size: 16, color: AppTheme.primaryGold),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primaryGold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildFilterDropdown(
                              context,
                              context.tr('color'),
                              stonesProvider.selectedColor,
                              stonesProvider.colors,
                              (val) => stonesProvider.setSelectedColor(val!),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFilterDropdown(
                              context,
                              context.tr('sort_by'),
                              stonesProvider.sortBy,
                              stonesProvider.sortOptions,
                              (val) => stonesProvider.setSortBy(val!),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: stonesProvider.filteredStones.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              context.tr('no_results'),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        )
                      : MasonryGridView.count(
                          crossAxisCount: 2,
                          itemCount: stonesProvider.filteredStones.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          itemBuilder: (context, index) {
                            final stone = stonesProvider.filteredStones[index];
                            final isFavorite = stonesProvider.isFavorite(stone);

                            return StoneCard(
                              stone: stone,
                              isFavorite: isFavorite,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/stone-details',
                                  arguments: stone,
                                );
                              },
                              onFavoriteTap: () {
                                stonesProvider.toggleFavorite(stone);
                              },
                            );
                          },
                        ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add-stone'),
        backgroundColor: Theme.of(context).primaryColor,
        child: Icon(
          Icons.add,
          color: isDarkMode ? Colors.black : Colors.white,
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, StonesProvider stonesProvider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildStatCard(
            context,
            context.tr('total_stones'),
            stonesProvider.allStones.length.toString(),
            Icons.layers,
            Colors.blue,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            context,
            context.tr('categories_count'),
            (stonesProvider.categories.length - 1).toString(), // Subtract 'All'
            Icons.category,
            Colors.orange,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            context,
            context.tr('favorites_count'),
            stonesProvider.favorites.length.toString(),
            Icons.favorite,
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.darkGrey : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(
    BuildContext context,
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // Determine translation function based on label
    String translateItem(String item) {
      if (label == context.tr('color')) {
        return context.trColor(item);
      } else if (label == context.tr('sort_by')) {
        return context.trSortOption(item);
      }
      return item;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.darkGrey : AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: isDarkMode ? AppTheme.darkGrey : AppTheme.lightGrey,
          isExpanded: true,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 13,
          ),
          icon: Icon(
            Icons.arrow_drop_down,
            color: Theme.of(context).primaryColor,
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(translateItem(item)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context, StonesProvider provider) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.tr('add_new_category')),
        content: TextField(
          controller: textController,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.tr('enter_category_name'),
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.tr('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final categoryName = textController.text.trim();
              if (categoryName.isNotEmpty) {
                provider.addCustomCategory(categoryName);
                Navigator.pop(context);
              }
            },
            child: Text(AppLocalizations.of(context)!.tr('add')),
          ),
        ],
      ),
    );
  }
}
