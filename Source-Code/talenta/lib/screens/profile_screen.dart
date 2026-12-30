import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'my_skills_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppAuthProvider? authProvider = AuthScope.maybeOf(context);
    final UserProfile? profile = authProvider?.profile;
    final User? user = authProvider?.user ??
        (Firebase.apps.isNotEmpty ? FirebaseAuth.instance.currentUser : null);

    final String displayName = profile?.name.trim().isNotEmpty == true
        ? profile!.name.trim()
        : (user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : 'Talenta Member');
    final String subtitle =
        profile?.email ?? user?.email ?? 'Connected to talenta-254';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: const Icon(Icons.person_outline, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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
                  subtitle: const Text('View, edit, or delete your skills'),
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
                  leading: Icon(Icons.verified_user_outlined, color: colorScheme.primary),
                  title: const Text('Account & Security'),
                  subtitle: const Text('Persistent Firebase Auth session'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(),
                ListTile(
                  leading: Icon(Icons.cloud_done_outlined, color: colorScheme.secondary),
                  title: const Text('Cloud Sync'),
                  subtitle: const Text('Cloud Firestore profile synced'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(),
                ListTile(
                  leading: Icon(Icons.logout, color: colorScheme.error),
                  title: const Text('Log Out'),
                  onTap: () => _signOut(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
