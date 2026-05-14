import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stones_provider.dart';
import '../models/project.dart';
import '../models/stone.dart';
import '../theme/app_theme.dart';
import '../localization/app_localization.dart';

class ProjectDetailsScreen extends StatefulWidget {
  final Project project;

  const ProjectDetailsScreen({super.key, required this.project});

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  late Project _project;

  @override
  void initState() {
    super.initState();
    _project = widget.project;
  }

  void _showAddStoneDialog(BuildContext context, StonesProvider provider) {
    final allStones = provider.allStones;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      context.tr('select_stone'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: allStones.length,
                  itemBuilder: (context, index) {
                    final stone = allStones[index];
                    return ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[300],
                        ),
                        child: stone.imageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  stone.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.image),
                                ),
                              )
                            : const Icon(Icons.image),
                      ),
                      title: Text(stone.name),
                      subtitle: Text('\$${stone.pricePerMeter.toStringAsFixed(0)}/m²'),
                      trailing: IconButton(
                        icon: Icon(Icons.add_circle, color: Theme.of(context).primaryColor),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showStoneDimensionsDialog(context, provider, stone);
                        },
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _showStoneDimensionsDialog(context, provider, stone);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStoneDimensionsDialog(BuildContext context, StonesProvider provider, Stone stone) {
    final lengthController = TextEditingController();
    final widthController = TextEditingController();
    final notesController = TextEditingController();
    double wastage = 10;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.tr('add_to_project')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stone Info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[300],
                        ),
                        child: stone.imageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  stone.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.image),
                                ),
                              )
                            : const Icon(Icons.image),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stone.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '\$${stone.pricePerMeter.toStringAsFixed(0)}/m²',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Dimensions
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: lengthController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.tr('length'),
                          border: const OutlineInputBorder(),
                          suffixText: 'm',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: widthController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.tr('width'),
                          border: const OutlineInputBorder(),
                          suffixText: 'm',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Wastage
                Text(
                  '${context.tr('wastage') ?? 'Wastage'}: ${wastage.toInt()}%',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Slider(
                  value: wastage,
                  min: 0,
                  max: 30,
                  divisions: 30,
                  onChanged: (value) {
                    setDialogState(() {
                      wastage = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                
                // Notes
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: context.tr('notes'),
                    border: const OutlineInputBorder(),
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
            ElevatedButton(
              onPressed: () {
                final length = double.tryParse(lengthController.text) ?? 0;
                final width = double.tryParse(widthController.text) ?? 0;
                
                if (length > 0 && width > 0) {
                  final item = ProjectItem(
                    stone: stone,
                    length: length,
                    width: width,
                    wastage: wastage / 100,
                    notes: notesController.text,
                  );
                  
                  provider.addProjectItem(_project.id, item);
                  
                  // Update local project
                  setState(() {
                    _project = _project.copyWith(
                      items: [..._project.items, item],
                    );
                  });
                  
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.tr('item_added_to_project')),
                    ),
                  );
                }
              },
              child: Text(context.tr('add')),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteItemConfirmation(BuildContext context, StonesProvider provider, ProjectItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('confirm_delete')),
        content: Text('${item.stone.name}\n${item.length}x${item.width} m'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () {
              provider.removeProjectItem(_project.id, item.id);
              setState(() {
                final updatedItems = _project.items.where((i) => i.id != item.id).toList();
                _project = _project.copyWith(items: updatedItems);
              });
              Navigator.pop(ctx);
            },
            child: Text(
              context.tr('delete'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<StonesProvider>();
    
    // Get latest project data from provider
    final currentProject = provider.projects.firstWhere(
      (p) => p.id == _project.id,
      orElse: () => _project,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(currentProject.name),
      ),
      body: Column(
        children: [
          // Project Summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem(
                      context,
                      Icons.layers,
                      '${currentProject.items.length}',
                      context.tr('items'),
                    ),
                    _buildSummaryItem(
                      context,
                      Icons.square_foot,
                      '${currentProject.items.fold<double>(0, (sum, item) => sum + item.totalAreaWithWastage).toStringAsFixed(1)} m²',
                      context.tr('total_area'),
                    ),
                    _buildSummaryItem(
                      context,
                      Icons.attach_money,
                      '\$${currentProject.totalCost.toStringAsFixed(0)}',
                      context.tr('total_cost'),
                      isHighlighted: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Items List
          Expanded(
            child: currentProject.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_shopping_cart,
                          size: 64,
                          color: Colors.grey.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          context.tr('no_items'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.tr('add_stone_hint'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: currentProject.items.length,
                    itemBuilder: (context, index) {
                      final item = currentProject.items[index];
                      return _buildProjectItemCard(context, provider, item, isDarkMode);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStoneDialog(context, provider),
        icon: const Icon(Icons.add),
        label: Text(context.tr('add_stone')),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    IconData icon,
    String value,
    String label, {
    bool isHighlighted = false,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: isHighlighted ? AppTheme.primaryGold : Theme.of(context).primaryColor,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isHighlighted ? AppTheme.primaryGold : null,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildProjectItemCard(
    BuildContext context,
    StonesProvider provider,
    ProjectItem item,
    bool isDarkMode,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.darkGrey : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Stone Image
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[300],
              ),
              child: item.stone.imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.stone.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.image),
                      ),
                    )
                  : const Icon(Icons.image),
            ),
            const SizedBox(width: 12),
            
            // Stone Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.stone.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.length} x ${item.width} m = ${item.area.toStringAsFixed(2)} m²',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Row(
                    children: [
                      Text(
                        '+${(item.wastage * 100).toInt()}% ${context.tr('wastage') ?? 'wastage'}',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '= ${item.totalAreaWithWastage.toStringAsFixed(2)} m²',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Price and Delete
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${item.totalCost.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGold,
                  ),
                ),
                const SizedBox(height: 4),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _showDeleteItemConfirmation(context, provider, item),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

