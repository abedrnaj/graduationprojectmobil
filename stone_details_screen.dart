import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/stone.dart';
import '../providers/stones_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localization.dart';
import '../widgets/stone_image.dart';
import '../widgets/stone_calculator.dart';
import '../widgets/fullscreen_image_viewer.dart';
import '../services/pdf_service.dart';

class StoneDetailsScreen extends StatelessWidget {
  final Stone stone;

  const StoneDetailsScreen({super.key, required this.stone});

  Future<void> _launchWhatsApp(BuildContext context, String stoneName) async {
    final message = "${context.tr('whatsapp_message')}$stoneName";
    // Updated phone number: +972 56-951-2160
    final url = "https://wa.me/972569512160?text=${Uri.encodeFull(message)}";
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('error'))),
        );
      }
    }
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('confirm_delete')),
        content: Text(context.tr('confirm_delete')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () {
              Provider.of<StonesProvider>(context, listen: false).deleteStone(stone.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text(
              context.tr('delete'),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotesDialog(BuildContext context, StonesProvider provider, Stone currentStone) {
    final controller = TextEditingController(text: currentStone.notes);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('notes') ?? 'Notes'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: context.tr('add_notes') ?? 'Add your notes here...',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () {
              provider.updateStoneNotes(currentStone.id, controller.text);
              Navigator.pop(ctx);
            },
            child: Text(context.tr('save')),
          ),
        ],
      ),
    );
  }

  void _showAddToProjectDialog(BuildContext context, Stone currentStone) {
    final provider = Provider.of<StonesProvider>(context, listen: false);
    final projects = provider.projects;

    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('no_projects')),
          action: SnackBarAction(
            label: context.tr('add_project'),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/projects');
            },
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('select_project')),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              return ListTile(
                leading: const Icon(Icons.folder_special),
                title: Text(project.name),
                subtitle: Text('${project.items.length} items'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(
                    context,
                    '/project-details',
                    arguments: project,
                  );
                },
              );
            },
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

  @override
  Widget build(BuildContext context) {
    // Add to recently viewed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StonesProvider>().addToRecentlyViewed(stone);
    });

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.pushNamed(
                context,
                '/add-stone',
                arguments: stone,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () => _showDeleteDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              final text = '${context.tr('stone_name')}: ${stone.name}\n'
                  '${context.tr('categories')}: ${stone.category}\n'
                  '${context.tr('color')}: ${stone.color}\n'
                  '${context.tr('origin')}: ${stone.origin}\n'
                  '${context.tr('description')}: ${stone.description}';
              Share.share(text);
            },
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () {
              final languageCode = context.read<LanguageProvider>().languageCode;
              PdfService.generateStonePdf(stone, languageCode: languageCode);
            },
          ),
          Consumer<StonesProvider>(
            builder: (context, stonesProvider, _) {
              final currentStone = stonesProvider.allStones.firstWhere(
                (s) => s.id == stone.id,
                orElse: () => stone,
              );
              final isFavorite = stonesProvider.isFavorite(currentStone);
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
                onPressed: () {
                  stonesProvider.toggleFavorite(currentStone);
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<StonesProvider>(
        builder: (context, stonesProvider, _) {
          final currentStone = stonesProvider.allStones.firstWhere(
            (s) => s.id == stone.id,
            orElse: () => stone,
          );
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FullscreenImageViewer(
                          imageUrl: currentStone.imageUrl,
                          tag: 'stone_${currentStone.id}',
                        ),
                      ),
                    );
                  },
                  child: Hero(
                    tag: 'stone_${currentStone.id}',
                    child: SizedBox(
                      height: 300,
                      width: double.infinity,
                      child: StoneImage(
                        imageUrl: currentStone.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentStone.name,
                                  style: Theme.of(context).textTheme.displayMedium,
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                                    border: Border.all(
                                      color: Theme.of(context).primaryColor,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    currentStone.category,
                                    style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // View count display
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.visibility,
                                  size: 18,
                                  color: Theme.of(context).primaryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${currentStone.viewCount}',
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Rating stars
                      Row(
                        children: [
                          ...List.generate(5, (index) {
                            return GestureDetector(
                              onTap: () {
                                stonesProvider.updateStoneRating(currentStone.id, (index + 1).toDouble());
                              },
                              child: Icon(
                                index < currentStone.rating ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 28,
                              ),
                            );
                          }),
                          const SizedBox(width: 8),
                          Text(
                            currentStone.rating > 0 ? '${currentStone.rating.toStringAsFixed(1)}/5' : '',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      // Details sections
                    ],
                  ),
                ),
                // Notes Section
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.note, color: Theme.of(context).primaryColor, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            context.tr('notes') ?? 'Notes',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Theme.of(context).primaryColor,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF2D2D2D)
                              : const Color(0xFFEEEEEE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: currentStone.notes.isNotEmpty
                            ? Text(
                                currentStone.notes,
                                style: Theme.of(context).textTheme.bodyLarge,
                              )
                            : GestureDetector(
                                onTap: () => _showNotesDialog(context, stonesProvider, currentStone),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_circle_outline,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      context.tr('add_notes') ?? 'Add notes',
                                      style: TextStyle(
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      if (currentStone.notes.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextButton.icon(
                            onPressed: () => _showNotesDialog(context, stonesProvider, currentStone),
                            icon: const Icon(Icons.edit, size: 16),
                            label: Text(context.tr('edit_notes') ?? 'Edit'),
                          ),
                        ),
                    ],
                  ),
                ),
                // Description Section - Full Width
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 24, 0, 24),
                  child: _buildDetailSection(
                    context,
                    context.tr('description_label'),
                    currentStone.description,
                    Icons.description,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 0),
                      _buildDetailSection(
                        context,
                        context.tr('color_label'),
                        currentStone.color,
                        Icons.palette,
                      ),
                      const SizedBox(height: 24),
                      _buildDetailSection(
                        context,
                        context.tr('origin_label'),
                        currentStone.origin,
                        Icons.public,
                      ),
                      const SizedBox(height: 24),
                      _buildDetailSection(
                        context,
                        context.tr('usage_label'),
                        currentStone.usage,
                        Icons.build,
                      ),
                      const SizedBox(height: 32),
                      // Calculator Section
                      StoneCalculator(
                        pricePerMeter: currentStone.pricePerMeter,
                        priceType: currentStone.priceType,
                      ),
                      const SizedBox(height: 40),
                      // WhatsApp Contact Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _launchWhatsApp(context, currentStone.name),
                          icon: const Icon(Icons.chat, color: Colors.green),
                          label: Text(
                            context.tr('contact_whatsapp'),
                            style: const TextStyle(fontSize: 16, color: Colors.green),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.green),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Compare Button
                      SizedBox(
                        width: double.infinity,
                        child: Consumer<StonesProvider>(
                          builder: (context, stonesProvider, _) {
                            final isInCompare = stonesProvider.isInCompareList(currentStone);
                            return OutlinedButton.icon(
                              onPressed: () {
                                stonesProvider.toggleCompare(currentStone);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isInCompare
                                          ? '${currentStone.name} ${context.tr('removed_from_compare')}'
                                          : '${currentStone.name} ${context.tr('added_to_compare')}',
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                              icon: Icon(
                                isInCompare ? Icons.compare : Icons.compare_arrows,
                                color: isInCompare ? Colors.orange : Theme.of(context).primaryColor,
                              ),
                              label: Text(
                                isInCompare ? context.tr('remove_from_compare') : context.tr('add_to_compare'),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isInCompare ? Colors.orange : Theme.of(context).primaryColor,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: isInCompare ? Colors.orange : Theme.of(context).primaryColor,
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Add to Project Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _showAddToProjectDialog(context, currentStone),
                          icon: const Icon(Icons.folder_special, color: Colors.blue),
                          label: Text(
                            context.tr('add_to_project'),
                            style: const TextStyle(fontSize: 16, color: Colors.blue),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.blue),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // QR Code Button - Disabled due to compatibility issues
                      /*
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _showQRCodeDialog(context, currentStone),
                          icon: const Icon(Icons.qr_code, color: Colors.purple),
                          label: Text(
                            context.tr('qr_code'),
                            style: const TextStyle(fontSize: 16, color: Colors.purple),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.purple),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      */
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailSection(
    BuildContext context,
    String title,
    String content,
    IconData icon,
  ) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor, size: 20),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).primaryColor,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF2D2D2D)
                  : const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              content,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.6,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
