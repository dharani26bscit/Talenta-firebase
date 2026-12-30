import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/favorite_item.dart';
import '../models/learn_request.dart';
import '../models/skill_item.dart';
import '../providers/auth_provider.dart';
import '../repositories/favorite_repository.dart';
import '../repositories/request_repository.dart';
import '../theme/app_theme.dart';
import 'mentor_profile_screen.dart';

class SkillDetailScreen extends StatefulWidget {
  const SkillDetailScreen({
    super.key,
    required this.skill,
  });

  final SkillItem skill;

  @override
  State<SkillDetailScreen> createState() => _SkillDetailScreenState();
}

class _SkillDetailScreenState extends State<SkillDetailScreen> {
  bool _isSubmitting = false;
  bool _requestSent = false;
  bool _isFavorite = false;

  Future<void> _toggleFavorite() async {
    final bool next = !_isFavorite;
    setState(() => _isFavorite = next);

    if (Firebase.apps.isNotEmpty) {
      final AppAuthProvider? auth = AuthScope.maybeOf(context);
      final String userId = auth?.user?.uid ?? 'guest';
      final FavoriteRepository repo = FavoriteRepository();
      if (next) {
        await repo.addFavorite(
          FavoriteItem(
            id: '${userId}_${widget.skill.id}',
            userId: userId,
            skillId: widget.skill.id,
            skillTitle: widget.skill.title,
            mentorName: widget.skill.mentorName,
            category: widget.skill.category,
            rating: widget.skill.rating,
            createdAt: DateTime.now(),
          ),
        );
      } else {
        await repo.removeFavorite(
          userId: userId,
          skillId: widget.skill.id,
        );
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          next ? 'Added to favorites.' : 'Removed from favorites.',
        ),
      ),
    );
  }

  Future<void> _requestToLearn() async {
    final TextEditingController noteController = TextEditingController();
    final String? note = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Request to Learn'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Send a learning request to ${widget.skill.mentorName} for "${widget.skill.title}".',
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Message (optional)',
                  hintText: 'Share your goals or preferred schedule...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(noteController.text.trim()),
              child: const Text('Send Request'),
            ),
          ],
        );
      },
    );
    noteController.dispose();

    if (note == null || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      if (Firebase.apps.isNotEmpty) {
        final AppAuthProvider? auth = AuthScope.maybeOf(context);
        final String learnerUid = auth?.user?.uid ?? 'guest';
        final String learnerName =
            auth?.profile?.name.trim().isNotEmpty == true
                ? auth!.profile!.name.trim()
                : (auth?.user?.displayName?.trim().isNotEmpty == true
                    ? auth!.user!.displayName!.trim()
                    : 'Talenta Learner');

        await RequestRepository().createRequest(
          LearnRequest(
            id: '',
            skillId: widget.skill.id,
            skillTitle: widget.skill.title,
            mentorName: widget.skill.mentorName,
            category: widget.skill.category,
            learnerUid: learnerUid,
            learnerName: learnerName,
            note: note,
            createdAt: DateTime.now(),
          ),
        );
      }

      if (!mounted) return;
      setState(() => _requestSent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Learning request sent to ${widget.skill.mentorName}.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not send request. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final SkillItem skill = widget.skill;
    final String description = skill.description.trim().isNotEmpty
        ? skill.description.trim()
        : 'Learn ${skill.title} with ${skill.mentorName} through hands-on guidance, practical feedback, and structured sessions.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Details'),
        actions: [
          IconButton(
            tooltip:
                _isFavorite ? 'Remove from favorites' : 'Save to favorites',
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _isFavorite ? colorScheme.error : null,
            ),
          ),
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            SkillItem.iconForCategory(skill.category),
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            skill.category,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            skill.rating.toStringAsFixed(1),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  skill.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MentorProfileScreen(
                      mentorName: skill.mentorName,
                      mentorId: skill.ownerId,
                      primaryCategory: skill.category,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mentor Profile',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: colorScheme.primaryContainer,
                          foregroundColor: colorScheme.onPrimaryContainer,
                          child: Text(
                            skill.mentorName.isNotEmpty
                                ? skill.mentorName.substring(0, 1).toUpperCase()
                                : 'M',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                skill.mentorName,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${skill.category} Mentor • Tap to view profile',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.verified_outlined,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Skill Description',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: (_isSubmitting || _requestSent) ? null : _requestToLearn,
            icon: _isSubmitting
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.onPrimary,
                    ),
                  )
                : Icon(
                    _requestSent
                        ? Icons.check_circle_outline
                        : Icons.school_outlined,
                  ),
            label: Text(
              _requestSent ? 'Request Sent' : 'Request to Learn',
            ),
          ),
        ],
      ),
    );
  }
}
