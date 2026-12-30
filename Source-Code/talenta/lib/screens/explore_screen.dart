import 'package:material_ui/material_ui.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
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

  static const List<({String name, String role, String category})> _items = [
    (name: 'Aarav Menon', role: 'Flutter & Firebase Engineer', category: 'Technology'),
    (name: 'Maya Lin', role: 'Digital Illustrator & UI Designer', category: 'Art'),
    (name: 'Noah Brooks', role: 'Music Producer & Guitarist', category: 'Music'),
    (name: 'Sofia Vega', role: 'Spanish & French Coach', category: 'Language'),
    (name: 'Liam Carter', role: 'Strength & Mobility Trainer', category: 'Fitness'),
    (name: 'Zoya Khan', role: 'Startup Strategy Consultant', category: 'Business'),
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

    final List<({String name, String role, String category})> filtered = _items
        .where((item) {
          final bool matchesCategory =
              _selectedCategory == 'All' || item.category == _selectedCategory;
          final String q = _query.trim().toLowerCase();
          final bool matchesQuery = q.isEmpty ||
              item.name.toLowerCase().contains(q) ||
              item.role.toLowerCase().contains(q);
          return matchesCategory && matchesQuery;
        })
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search talent or skills...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final bool selected = _selectedCategory == category.label;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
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
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No matching talent found.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            ...filtered.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      foregroundColor: colorScheme.onPrimaryContainer,
                      child: Text(item.name.substring(0, 1)),
                    ),
                    title: Text(item.name),
                    subtitle: Text(item.role),
                    trailing: Chip(label: Text(item.category)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
