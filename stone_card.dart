import 'package:flutter/material.dart';
import '../models/stone.dart';
import '../theme/app_theme.dart';
import './stone_image.dart';

class StoneCard extends StatelessWidget {
  final Stone stone;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  const StoneCard({
    super.key,
    required this.stone,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final cardBackground = isDarkMode ? AppTheme.darkGrey : Colors.white;
    final textColor = isDarkMode ? Colors.white : AppTheme.darkText;
    final subtitleColor = isDarkMode ? Colors.white70 : Colors.grey[700]!;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDarkMode ? AppTheme.darkGrey : Colors.grey.shade300,
            width: 1,
          ),
          color: cardBackground,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: 'stone_${stone.id}',
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        color: isDarkMode ? AppTheme.darkGrey : Colors.grey[200],
                        width: double.infinity,
                        child: StoneImage(
                          imageUrl: stone.imageUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: cardBackground,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stone.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? AppTheme.primaryGold : AppTheme.primaryGold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stone.category,
                          style: TextStyle(
                            fontSize: 12,
                            color: subtitleColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          stone.color,
                          style: TextStyle(
                            fontSize: 12,
                            color: subtitleColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: onFavoriteTap,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (isDarkMode ? AppTheme.darkBackground : Colors.white).withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: AppTheme.primaryGold,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
