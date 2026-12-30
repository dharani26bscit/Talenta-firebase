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

  static const List<String> _categories = [
    'All',
    'Design',
    'Flutter',
    'Backend',
    'AI / ML',
  ];

  static const List<({String name, String role, String category})> _items = [
    (name: 'Aarav Menon', role: 'Flutter & Firebase Engineer', category: 'Flutter'),
    (name: 'Maya Lin', role: 'Product & UI/UX Designer', category: 'Design'),
    (name: 'Liam Carter', role: 'Cloud & Firestore Architect', category: 'Backend'),
    (name: 'Zoya Khan', role: 'Applied ML Engineer', category: 'AI / ML'),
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
                final bool selected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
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
