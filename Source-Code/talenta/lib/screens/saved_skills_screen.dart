import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/favorite_item.dart';
import '../models/skill_item.dart';
import '../providers/auth_provider.dart';
import '../repositories/favorite_repository.dart';
import '../widgets/app_states.dart';
import '../widgets/skill_card.dart';
import 'skill_detail_screen.dart';

class SavedSkillsScreen extends StatelessWidget {
  const SavedSkillsScreen({
    super.key,
    this.favoritesStream,
    this.onRemoveFavorite,
    this.currentUid,
  });

  final Stream<List<FavoriteItem>>? favoritesStream;
  final Future<void> Function(FavoriteItem item)? onRemoveFavorite;
  final String? currentUid;

  Stream<List<FavoriteItem>> _resolveStream(BuildContext context) {
    if (favoritesStream != null) return favoritesStream!;
    final String uid =
        currentUid ?? AuthScope.maybeOf(context)?.user?.uid ?? '';
    if (Firebase.apps.isEmpty || uid.isEmpty) {
      return Stream.value(const <FavoriteItem>[]);
    }
    return FavoriteRepository().watchUserFavorites(uid);
  }

  Future<void> _remove(BuildContext context, FavoriteItem item) async {
    if (onRemoveFavorite != null) {
      await onRemoveFavorite!(item);
    } else if (Firebase.apps.isNotEmpty) {
      await FavoriteRepository().removeFavorite(
        userId: item.userId,
        skillId: item.skillId,
      );
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${item.skillTitle}" from saved skills.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Skills'),
      ),
      body: AppResponsiveBody(
        child: StreamBuilder<List<FavoriteItem>>(
          stream: _resolveStream(context),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const AppLoadingState(message: 'Loading saved skills...');
            }

            if (snapshot.hasError) {
              return const AppErrorState(
                message: 'Unable to load saved skills from Firestore.',
              );
            }

            final List<FavoriteItem> favorites =
                snapshot.data ?? const <FavoriteItem>[];
            if (favorites.isEmpty) {
              return const AppEmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'No saved skills yet.',
                subtitle: 'Tap the heart icon on any skill to save it here.',
              );
            }

          return LayoutBuilder(
            builder: (context, constraints) {
              final int crossAxisCount = constraints.maxWidth >= 720 ? 3 : 2;
              return GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 196,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final FavoriteItem fav = favorites[index];
                  return SkillCard(
                    title: fav.skillTitle,
                    mentorName: fav.mentorName,
                    category: fav.category,
                    rating: fav.rating,
                    imageIcon: SkillItem.iconForCategory(fav.category),
                    isFavorite: true,
                    onToggleFavorite: () => _remove(context, fav),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SkillDetailScreen(
                            skill: SkillItem(
                              id: fav.skillId,
                              title: fav.skillTitle,
                              mentorName: fav.mentorName,
                              category: fav.category,
                              rating: fav.rating,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
          },
        ),
      ),
    );
  }
}
