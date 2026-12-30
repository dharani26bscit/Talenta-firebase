import 'package:material_ui/material_ui.dart';

import '../models/skill_item.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/skill_card.dart';
import 'skill_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateToTab,
  });

  final ValueChanged<int> onNavigateToTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';

  static const List<({String label, IconData icon})> _categories = [
    (label: 'All', icon: Icons.apps_rounded),
    (label: 'Technology', icon: Icons.memory_rounded),
    (label: 'Art', icon: Icons.palette_outlined),
    (label: 'Music', icon: Icons.music_note_rounded),
    (label: 'Language', icon: Icons.translate_rounded),
    (label: 'Fitness', icon: Icons.fitness_center_rounded),
    (label: 'Business', icon: Icons.business_center_outlined),
  ];

  static const List<
      ({
        String title,
        String mentor,
        String category,
        double rating,
        IconData icon,
      })> _featuredSkills = [
    (
      title: 'Flutter & Cloud Architecture',
      mentor: 'Aarav Menon',
      category: 'Technology',
      rating: 4.9,
      icon: Icons.memory_rounded,
    ),
    (
      title: 'Digital Illustration & Color',
      mentor: 'Maya Lin',
      category: 'Art',
      rating: 4.8,
      icon: Icons.palette_outlined,
    ),
    (
      title: 'Acoustic Guitar & Theory',
      mentor: 'Noah Brooks',
      category: 'Music',
      rating: 4.7,
      icon: Icons.music_note_rounded,
    ),
    (
      title: 'Conversational Spanish',
      mentor: 'Sofia Vega',
      category: 'Language',
      rating: 4.9,
      icon: Icons.translate_rounded,
    ),
    (
      title: 'Strength & Mobility Coaching',
      mentor: 'Liam Carter',
      category: 'Fitness',
      rating: 4.8,
      icon: Icons.fitness_center_rounded,
    ),
    (
      title: 'Startup Pitch & Strategy',
      mentor: 'Zoya Khan',
      category: 'Business',
      rating: 4.9,
      icon: Icons.business_center_outlined,
    ),
  ];

  static const List<
      ({String title, String postedBy, String category, String tag})>
      _recentOpportunities = [
    (
      title: 'Mobile App UI & Flutter Build',
      postedBy: 'Nova Studio',
      category: 'Technology',
      tag: 'Remote',
    ),
    (
      title: 'Brand Mural & Cover Art',
      postedBy: 'Canvas Co.',
      category: 'Art',
      tag: 'Paid',
    ),
    (
      title: 'Podcast Intro Jingle Mixing',
      postedBy: 'Echo Media',
      category: 'Music',
      tag: 'Contract',
    ),
    (
      title: 'Bilingual Workshop Host',
      postedBy: 'Lingua Hub',
      category: 'Language',
      tag: 'Part-Time',
    ),
    (
      title: 'Morning HIIT Group Coach',
      postedBy: 'Pulse Studio',
      category: 'Fitness',
      tag: 'On-Site',
    ),
    (
      title: 'Go-To-Market Growth Advisor',
      postedBy: 'Orbit Labs',
      category: 'Business',
      tag: 'Advisory',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppAuthProvider? auth = AuthScope.maybeOf(context);
    final String? rawName =
        auth?.profile?.name.trim().isNotEmpty == true
            ? auth!.profile!.name.trim()
            : auth?.user?.displayName?.trim();
    final String greeting = (rawName != null && rawName.isNotEmpty)
        ? 'Welcome back, $rawName'
        : 'Welcome to Talenta';

    final String q = _query.trim().toLowerCase();

    final List<
        ({
          String title,
          String mentor,
          String category,
          double rating,
          IconData icon,
        })> skills = _featuredSkills.where((skill) {
      final bool matchesCategory =
          _selectedCategory == 'All' || skill.category == _selectedCategory;
      final bool matchesQuery = q.isEmpty ||
          skill.title.toLowerCase().contains(q) ||
          skill.mentor.toLowerCase().contains(q) ||
          skill.category.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    final List<({String title, String postedBy, String category, String tag})>
        opportunities = _recentOpportunities.where((opp) {
      final bool matchesCategory =
          _selectedCategory == 'All' || opp.category == _selectedCategory;
      final bool matchesQuery = q.isEmpty ||
          opp.title.toLowerCase().contains(q) ||
          opp.postedBy.toLowerCase().contains(q) ||
          opp.category.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Talenta'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              gradient: const LinearGradient(
                colors: [
                  AppTheme.primarySeed,
                  AppTheme.secondaryPurple,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Discover skills, connect with creators, and explore new opportunities.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search skills, mentors, or opportunities...',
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
          const SizedBox(height: 20),
          Text(
            'Skill Categories',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final bool isSelected = _selectedCategory == category.label;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      category.icon,
                      size: 18,
                      color: isSelected
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.primary,
                    ),
                    label: Text(category.label),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category.label),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Featured Skills',
                style: theme.textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () => widget.onNavigateToTab(1),
                child: const Text('Explore all'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (skills.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No featured skills match your filter.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            SizedBox(
              height: 204,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: skills.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final skill = skills[index];
                  return SkillCard(
                    width: 236,
                    title: skill.title,
                    mentorName: skill.mentor,
                    category: skill.category,
                    rating: skill.rating,
                    imageIcon: skill.icon,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SkillDetailScreen(
                            skill: SkillItem(
                              id: 'featured-$index',
                              title: skill.title,
                              mentorName: skill.mentor,
                              category: skill.category,
                              rating: skill.rating,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Opportunities',
                style: theme.textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () => widget.onNavigateToTab(2),
                child: const Text('Post new'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (opportunities.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No recent opportunities match your filter.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            ...opportunities.map(
              (opp) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.secondaryContainer,
                      foregroundColor: colorScheme.onSecondaryContainer,
                      child: const Icon(Icons.work_outline),
                    ),
                    title: Text(opp.title),
                    subtitle: Text('${opp.postedBy} • ${opp.category}'),
                    trailing: Chip(label: Text(opp.tag)),
                    onTap: () => widget.onNavigateToTab(3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
