import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/skill_item.dart';
import '../repositories/skill_repository.dart';
import '../widgets/skill_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    this.skillsStream,
  });

  final Stream<List<SkillItem>>? skillsStream;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';
  SkillSortOrder _sortOrder = SkillSortOrder.newest;

  static const List<({String label, IconData icon})> _categories = [
    (label: 'All', icon: Icons.apps_rounded),
    (label: 'Technology', icon: Icons.memory_rounded),
    (label: 'Art', icon: Icons.palette_outlined),
    (label: 'Music', icon: Icons.music_note_rounded),
    (label: 'Language', icon: Icons.translate_rounded),
    (label: 'Fitness', icon: Icons.fitness_center_rounded),
    (label: 'Business', icon: Icons.business_center_outlined),
  ];

  Stream<List<SkillItem>>? _resolveStream() {
    if (widget.skillsStream != null) return widget.skillsStream;
    if (Firebase.apps.isEmpty) return Stream.value(const <SkillItem>[]);
    return SkillRepository().watchSkills();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSkillDetails(SkillItem skill) {
    final ThemeData theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(label: Text(skill.category)),
                  const SizedBox(width: 8),
                  Chip(
                    avatar: const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: Colors.amber,
                    ),
                    label: Text(skill.rating.toStringAsFixed(1)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(skill.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                'Mentor: ${skill.mentorName}',
                style: theme.textTheme.titleMedium,
              ),
              if (skill.description.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  skill.description,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search by skill, category, or mentor...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final bool selected =
                          _selectedCategory == category.label;
                      return ChoiceChip(
                        avatar: Icon(
                          category.icon,
                          size: 18,
                          color: selected
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.primary,
                        ),
                        label: Text(category.label),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category.label),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<List<SkillItem>>(
              stream: _resolveStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
                                size: 36,
                                color: colorScheme.error,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Unable to load skills from Firestore.',
                                style: theme.textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                final List<SkillItem> allSkills = snapshot.data ?? const [];
                final List<SkillItem> filtered = SkillItem.sortSkills(
                  allSkills
                      .where(
                        (skill) => skill.matchesFilter(
                          query: _query,
                          selectedCategory: _selectedCategory,
                        ),
                      )
                      .toList(),
                  _sortOrder,
                );

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.explore_outlined,
                                size: 36,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                allSkills.isEmpty
                                    ? 'No skills available in Firestore yet.'
                                    : 'No matching skills found.',
                                style: theme.textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                allSkills.isEmpty
                                    ? 'Add skills to your Firestore "skills" collection or create one in the Create tab.'
                                    : 'Try adjusting your search or category filter.',
                                style: theme.textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                              if (allSkills.isNotEmpty &&
                                  (_query.isNotEmpty ||
                                      _selectedCategory != 'All')) ...[
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _query = '';
                                      _selectedCategory = 'All';
                                    });
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Reset filters'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${filtered.length} ${filtered.length == 1 ? 'skill' : 'skills'}',
                            style: theme.textTheme.bodyMedium,
                          ),
                          PopupMenuButton<SkillSortOrder>(
                            initialValue: _sortOrder,
                            onSelected: (SkillSortOrder order) {
                              setState(() => _sortOrder = order);
                            },
                            itemBuilder: (context) => SkillSortOrder.values
                                .map(
                                  (order) => PopupMenuItem<SkillSortOrder>(
                                    value: order,
                                    child: Text(order.label),
                                  ),
                                )
                                .toList(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colorScheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.sort_rounded,
                                    size: 16,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Sort: ${_sortOrder.label}',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(Icons.arrow_drop_down, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final int crossAxisCount =
                              constraints.maxWidth >= 720 ? 3 : 2;
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 196,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final SkillItem skill = filtered[index];
                              return SkillCard(
                                title: skill.title,
                                mentorName: skill.mentorName,
                                category: skill.category,
                                rating: skill.rating,
                                imageIcon:
                                    SkillItem.iconForCategory(skill.category),
                                onTap: () => _showSkillDetails(skill),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
