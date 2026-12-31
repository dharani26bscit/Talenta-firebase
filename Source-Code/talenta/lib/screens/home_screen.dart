import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../models/learn_request.dart';
import '../models/skill_item.dart';
import '../providers/auth_provider.dart';
import '../repositories/notification_repository.dart';
import '../repositories/request_repository.dart';
import '../repositories/skill_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/skill_card.dart';
import 'notifications_screen.dart';
import 'skill_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateToTab,
    this.skillsStream,
    this.requestsStream,
  });

  final ValueChanged<int> onNavigateToTab;
  final Stream<List<SkillItem>>? skillsStream;
  final Stream<List<LearnRequest>>? requestsStream;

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

  Stream<List<SkillItem>> _resolveSkillsStream() {
    if (widget.skillsStream != null) return widget.skillsStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <SkillItem>[]);
    return SkillRepository().watchSkills();
  }

  Stream<List<LearnRequest>> _resolveRequestsStream() {
    if (widget.requestsStream != null) return widget.requestsStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <LearnRequest>[]);
    return RequestRepository().watchRequests();
  }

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Talenta'),
        actions: [
          _NotificationBellButton(uid: auth?.user?.uid ?? ''),
        ],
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
          StreamBuilder<List<SkillItem>>(
            stream: _resolveSkillsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Unable to load skills from Firestore.',
                      style: theme.textTheme.bodyMedium,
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
                SkillSortOrder.rating,
              );

              if (filtered.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      allSkills.isEmpty
                          ? 'No skills in Firestore yet. Create one to get started!'
                          : 'No featured skills match your filter.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                );
              }

              return SizedBox(
                height: 204,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final SkillItem skill = filtered[index];
                    return SkillCard(
                      width: 236,
                      title: skill.title,
                      mentorName: skill.mentorName,
                      category: skill.category,
                      rating: skill.rating,
                      imageIcon: SkillItem.iconForCategory(skill.category),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SkillDetailScreen(skill: skill),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            },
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
          StreamBuilder<List<LearnRequest>>(
            stream: _resolveRequestsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Unable to load opportunities from Firestore.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                );
              }

              final List<LearnRequest> allRequests = snapshot.data ?? const [];
              final List<LearnRequest> filtered = allRequests.where((req) {
                final bool matchesCategory = _selectedCategory == 'All' ||
                    req.category.toLowerCase() ==
                        _selectedCategory.toLowerCase();
                final bool matchesQuery = q.isEmpty ||
                    req.skillTitle.toLowerCase().contains(q) ||
                    req.mentorName.toLowerCase().contains(q) ||
                    req.category.toLowerCase().contains(q) ||
                    req.learnerName.toLowerCase().contains(q);
                return matchesCategory && matchesQuery;
              }).toList();

              if (filtered.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      allRequests.isEmpty
                          ? 'No recent opportunities in Firestore yet.'
                          : 'No recent opportunities match your filter.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                );
              }

              return Column(
                children: filtered
                    .map(
                      (req) => Padding(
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
                            title: Text(req.skillTitle),
                            subtitle:
                                Text('${req.mentorName} • ${req.category}'),
                            trailing: Chip(label: Text(req.status)),
                            onTap: () => widget.onNavigateToTab(3),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}


class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final Stream<List<AppNotification>> stream =
        (Firebase.apps.isNotEmpty && uid.isNotEmpty)
            ? NotificationRepository().watchUserNotifications(uid)
            : Stream.value(const <AppNotification>[]);

    return StreamBuilder<List<AppNotification>>(
      stream: stream,
      builder: (context, snapshot) {
        final int unreadCount = (snapshot.data ?? const <AppNotification>[])
            .where((n) => !n.isRead)
            .length;
        return IconButton(
          tooltip: 'Notifications',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen(),
              ),
            );
          },
          icon: Badge(
            isLabelVisible: unreadCount > 0,
            label: Text('$unreadCount'),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }
}
