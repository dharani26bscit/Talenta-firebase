import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/learn_request.dart';
import '../models/skill_item.dart';
import '../models/user_profile.dart';
import '../providers/auth_provider.dart';
import '../repositories/request_repository.dart';
import '../repositories/skill_repository.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'my_skills_screen.dart';
import 'saved_skills_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.profileStream,
    this.offeredSkillsStream,
    this.learningRequestsStream,
    this.currentUid,
  });

  final Stream<UserProfile?>? profileStream;
  final Stream<List<SkillItem>>? offeredSkillsStream;
  final Stream<List<LearnRequest>>? learningRequestsStream;
  final String? currentUid;

  Stream<UserProfile?> _resolveProfileStream(
    BuildContext context,
    String uid,
  ) {
    if (profileStream != null) return profileStream!;
    if (Firebase.apps.isEmpty || uid.isEmpty) {
      return Stream.value(AuthScope.maybeOf(context)?.profile);
    }
    return UserRepository().watchUserProfile(uid);
  }

  Stream<List<SkillItem>> _resolveOfferedStream(String uid) {
    if (offeredSkillsStream != null) return offeredSkillsStream!;
    if (Firebase.apps.isEmpty || uid.isEmpty) {
      return Stream.value(const <SkillItem>[]);
    }
    return SkillRepository().watchUserSkills(uid);
  }

  Stream<List<LearnRequest>> _resolveLearningStream() {
    if (learningRequestsStream != null) return learningRequestsStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <LearnRequest>[]);
    return RequestRepository().watchRequests();
  }

  Future<void> _signOut(BuildContext context) async {
    final AppAuthProvider? authProvider = AuthScope.maybeOf(context);
    if (authProvider != null) {
      await authProvider.signOut();
    } else if (Firebase.apps.isNotEmpty) {
      await AuthService().signOut();
    }

    if (!context.mounted) return;
    if (authProvider == null) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  Future<void> _editBio(BuildContext context, UserProfile? current) async {
    if (current == null) return;
    final TextEditingController controller =
        TextEditingController(text: current.bio);
    final String? updatedBio = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit Bio'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Bio',
              hintText: 'Tell learners about your skills and interests...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
    if (updatedBio == null || !context.mounted) return;

    if (Firebase.apps.isNotEmpty) {
      await UserRepository().saveUserProfile(
        current.copyWith(bio: updatedBio),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppAuthProvider? authProvider = AuthScope.maybeOf(context);
    final User? authUser = authProvider?.user ??
        (Firebase.apps.isNotEmpty ? FirebaseAuth.instance.currentUser : null);
    final String uid = currentUid ?? authUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: AppResponsiveBody(
        child: StreamBuilder<UserProfile?>(
        stream: _resolveProfileStream(context, uid),
        builder: (context, profileSnapshot) {
          final UserProfile? profile =
              profileSnapshot.data ?? authProvider?.profile;
          final String username = profile?.name.trim().isNotEmpty == true
              ? profile!.name.trim()
              : (authUser?.displayName?.trim().isNotEmpty == true
                  ? authUser!.displayName!.trim()
                  : 'Talenta Member');
          final String email = profile?.email.trim().isNotEmpty == true
              ? profile!.email.trim()
              : (authUser?.email ?? 'Connected to talenta-254');
          final String bio = profile?.bio.trim().isNotEmpty == true
              ? profile!.bio.trim()
              : 'No bio added yet. Share what you teach or want to learn!';
          final String initials = username.isNotEmpty
              ? username.substring(0, 1).toUpperCase()
              : 'T';

          return StreamBuilder<List<SkillItem>>(
            stream: _resolveOfferedStream(uid),
            builder: (context, offeredSnap) {
              final Set<String> offeredTitles = <String>{
                ...?profile?.skillsOffered,
                ...(offeredSnap.data ?? const <SkillItem>[])
                    .map((s) => s.title),
              };

              return StreamBuilder<List<LearnRequest>>(
                stream: _resolveLearningStream(),
                builder: (context, requestsSnap) {
                  final List<LearnRequest> allRequests =
                      requestsSnap.data ?? const <LearnRequest>[];
                  final List<LearnRequest> userRequests = uid.isEmpty
                      ? allRequests
                      : allRequests
                          .where(
                            (r) =>
                                r.isLearner(uid) ||
                                r.isMentor(uid: uid, userName: username),
                          )
                          .toList();

                  final Iterable<LearnRequest> myLearningRequests = uid.isEmpty
                      ? allRequests
                      : allRequests.where((r) => r.isLearner(uid));
                  final Set<String> learningTitles = <String>{
                    ...?profile?.skillsLearning,
                    ...myLearningRequests.map((r) => r.skillTitle),
                  };

                  final List<LearnRequest> activeRequests = userRequests
                      .where(
                        (r) =>
                            r.statusEnum == RequestStatus.pending ||
                            r.statusEnum == RequestStatus.accepted,
                      )
                      .toList();
                  final List<LearnRequest> completedExchanges = userRequests
                      .where((r) => r.statusEnum == RequestStatus.completed)
                      .toList();

                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.primarySeed,
                                      AppTheme.secondaryPurple,
                                    ],
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundColor: colorScheme.primaryContainer,
                                  foregroundColor:
                                      colorScheme.onPrimaryContainer,
                                  child: profile?.photoUrl.isNotEmpty == true
                                      ? Text(
                                          initials,
                                          style: theme.textTheme.titleLarge,
                                        )
                                      : const Icon(
                                          Icons.person_outline,
                                          size: 30,
                                        ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      username,
                                      style: theme.textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      email,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit profile',
                                onPressed: () {
                                  final UserProfile target = profile ??
                                      UserProfile(
                                        uid: uid,
                                        name: username,
                                        email: email,
                                        createdAt: DateTime.now(),
                                      );
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          EditProfileScreen(profile: target),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.edit_outlined),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricTile(
                              label: 'Skills Offered',
                              count: offeredTitles.length,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MetricTile(
                              label: 'Skills Learning',
                              count: learningTitles.length,
                              color: colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricTile(
                              label: 'Active Requests',
                              count: activeRequests.length,
                              color: colorScheme.tertiary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MetricTile(
                              label: 'Completed Exchanges',
                              count: completedExchanges.length,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Bio',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  if (profile != null)
                                    IconButton(
                                      tooltip: 'Edit bio',
                                      onPressed: () =>
                                          _editBio(context, profile),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 20,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(bio, style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SkillsChipCard(
                        title: 'Skills Offered',
                        icon: Icons.workspace_premium_outlined,
                        emptyText: 'No skills offered yet.',
                        items: offeredTitles.toList(),
                      ),
                      const SizedBox(height: 16),
                      _SkillsChipCard(
                        title: 'Skills Learning',
                        icon: Icons.school_outlined,
                        emptyText: 'No skills in learning list yet.',
                        items: learningTitles.toList(),
                      ),
                      const SizedBox(height: 16),
                      _ExchangeListCard(
                        title: 'Active Requests',
                        icon: Icons.pending_actions_outlined,
                        emptyText: 'No active requests right now.',
                        requests: activeRequests,
                      ),
                      const SizedBox(height: 16),
                      _ExchangeListCard(
                        title: 'Completed Exchanges',
                        icon: Icons.task_alt_rounded,
                        emptyText: 'No completed exchanges yet.',
                        requests: completedExchanges,
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: Icon(
                                Icons.workspace_premium_outlined,
                                color: colorScheme.primary,
                              ),
                              title: const Text('My Published Skills'),
                              subtitle:
                                  const Text('View, edit, or delete your skills'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const MySkillsScreen(),
                                  ),
                                );
                              },
                            ),
                            const Divider(),
                            ListTile(
                              leading: Icon(
                                Icons.favorite_outline,
                                color: colorScheme.secondary,
                              ),
                              title: const Text('Saved Skills'),
                              subtitle:
                                  const Text('Your favorite skills in Firestore'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const SavedSkillsScreen(),
                                  ),
                                );
                              },
                            ),
                            const Divider(),
                            ListTile(
                              leading: Icon(
                                Icons.verified_user_outlined,
                                color: colorScheme.primary,
                              ),
                              title: const Text('Account & Security'),
                              subtitle:
                                  const Text('Persistent Firebase Auth session'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {},
                            ),
                            const Divider(),
                            ListTile(
                              leading: Icon(
                                Icons.cloud_done_outlined,
                                color: colorScheme.secondary,
                              ),
                              title: const Text('Cloud Sync'),
                              subtitle:
                                  const Text('Cloud Firestore profile synced'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {},
                            ),
                            const Divider(),
                            ListTile(
                              leading:
                                  Icon(Icons.logout, color: colorScheme.error),
                              title: const Text('Log Out'),
                              onTap: () => _signOut(context),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: theme.textTheme.headlineSmall?.copyWith(color: color),
            ),
            const SizedBox(height: 4),
            Text(label, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _SkillsChipCard extends StatelessWidget {
  const _SkillsChipCard({
    required this.title,
    required this.icon,
    required this.emptyText,
    required this.items,
  });

  final String title;
  final IconData icon;
  final String emptyText;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              Text(emptyText, style: theme.textTheme.bodyMedium)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: items
                    .map((label) => Chip(label: Text(label)))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _ExchangeListCard extends StatelessWidget {
  const _ExchangeListCard({
    required this.title,
    required this.icon,
    required this.emptyText,
    required this.requests,
  });

  final String title;
  final IconData icon;
  final String emptyText;
  final List<LearnRequest> requests;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            if (requests.isEmpty)
              Text(emptyText, style: theme.textTheme.bodyMedium)
            else
              ...requests.map(
                (req) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              req.skillTitle,
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              '${req.mentorName} • ${req.category}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Chip(label: Text(req.statusEnum.label)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
