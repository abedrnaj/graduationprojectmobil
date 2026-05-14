import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../providers/stones_provider.dart';
import '../localization/app_localization.dart';
import '../widgets/stone_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(context.tr('favorites')),
          ],
        ),
        centerTitle: true,
      ),
      body: Consumer<StonesProvider>(
        builder: (context, stonesProvider, _) {
          if (stonesProvider.favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.tr('no_favorites'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('add_favorites_hint'),
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(context.tr('home')),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  MasonryGridView.count(
                    crossAxisCount: 2,
                    itemCount: stonesProvider.favorites.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    itemBuilder: (context, index) {
                      final stone = stonesProvider.favorites[index];

                      return StoneCard(
                        stone: stone,
                        isFavorite: true,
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
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
