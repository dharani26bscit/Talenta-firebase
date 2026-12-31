import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/learn_request.dart';
import '../models/skill_item.dart';
import '../models/skill_review.dart';
import '../models/user_profile.dart';
import '../repositories/request_repository.dart';
import '../repositories/review_repository.dart';
import '../repositories/skill_repository.dart';
import '../repositories/user_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import '../widgets/skill_card.dart';
import 'skill_detail_screen.dart';

class MentorProfileScreen extends StatelessWidget {
  const MentorProfileScreen({
    super.key,
    required this.mentorName,
    this.mentorId = '',
    this.primaryCategory = 'Technology',
    this.profileStream,
    this.skillsStream,
    this.opportunitiesStream,
    this.reviewsStream,
  });

  final String mentorName;
  final String mentorId;
  final String primaryCategory;
  final Stream<UserProfile?>? profileStream;
  final Stream<List<SkillItem>>? skillsStream;
  final Stream<List<LearnRequest>>? opportunitiesStream;
  final Stream<List<SkillReview>>? reviewsStream;

  Stream<UserProfile?> _resolveProfileStream() {
    if (profileStream != null) return profileStream!;
    if (Firebase.apps.isEmpty || mentorId.isEmpty) {
      return Stream.value(null);
    }
    return UserRepository().watchUserProfile(mentorId);
  }

  Stream<List<SkillItem>> _resolveSkillsStream() {
    if (skillsStream != null) return skillsStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <SkillItem>[]);
    return SkillRepository().watchSkills();
  }

  Stream<List<LearnRequest>> _resolveOpportunitiesStream() {
    if (opportunitiesStream != null) return opportunitiesStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <LearnRequest>[]);
    return RequestRepository().watchRequests();
  }

  Stream<List<SkillReview>> _resolveReviewsStream() {
    if (reviewsStream != null) return reviewsStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <SkillReview>[]);
    return ReviewRepository().watchAllReviews();
  }

  bool _matchesMentorReview(SkillReview review) {
    if (mentorId.isNotEmpty && review.mentorId.isNotEmpty) {
      return review.mentorId == mentorId;
    }
    return review.mentorName.toLowerCase() == mentorName.toLowerCase();
  }

  bool _matchesMentorSkill(SkillItem skill) {
    if (mentorId.isNotEmpty && skill.ownerId.isNotEmpty) {
      return skill.ownerId == mentorId;
    }
    return skill.mentorName.toLowerCase() == mentorName.toLowerCase();
  }

  bool _matchesMentorOpportunity(LearnRequest req) {
    return req.mentorName.toLowerCase() == mentorName.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final String initial = mentorName.trim().isNotEmpty
        ? mentorName.trim().substring(0, 1).toUpperCase()
        : 'M';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mentor Profile'),
      ),
      body: AppResponsiveBody(
        child: StreamBuilder<UserProfile?>(
        stream: _resolveProfileStream(),
        builder: (context, profileSnap) {
          final UserProfile? profile = profileSnap.data;
          final String displayName =
              profile?.name.trim().isNotEmpty == true
                  ? profile!.name.trim()
                  : mentorName;
          final String bio = profile?.bio.trim().isNotEmpty == true
              ? profile!.bio.trim()
              : '$displayName mentors learners in $primaryCategory with practical, project-focused sessions.';

          return StreamBuilder<List<SkillItem>>(
            stream: _resolveSkillsStream(),
            builder: (context, skillsSnap) {
              final List<SkillItem> offeredSkills = (skillsSnap.data ?? const [])
                  .where(_matchesMentorSkill)
                  .toList();

              return StreamBuilder<List<SkillReview>>(
                stream: _resolveReviewsStream(),
                builder: (context, reviewsSnap) {
                  final List<SkillReview> reviews =
                      (reviewsSnap.data ?? const <SkillReview>[])
                          .where(_matchesMentorReview)
                          .toList();

                  final double avgRating = reviews.isNotEmpty
                      ? reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                          reviews.length
                      : (offeredSkills.isEmpty
                          ? 4.8
                          : offeredSkills
                                  .map((s) => s.rating)
                                  .reduce((a, b) => a + b) /
                              offeredSkills.length);

                  final String ratingText = reviews.isNotEmpty
                      ? '${avgRating.toStringAsFixed(1)} (${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}) • ${offeredSkills.length} ${offeredSkills.length == 1 ? 'Skill' : 'Skills'}'
                      : '${avgRating.toStringAsFixed(1)} Rating • ${offeredSkills.length} ${offeredSkills.length == 1 ? 'Skill' : 'Skills'}';

                  return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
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
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          foregroundColor: Colors.white,
                          child: Text(
                            initial,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      displayName,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(color: Colors.white),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified_outlined,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$primaryCategory Mentor',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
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
                                      ratingText,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('About Mentor', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text(bio, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Offered Skills', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  if (offeredSkills.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          'No offered skills listed yet.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 204,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: offeredSkills.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final SkillItem skill = offeredSkills[index];
                          return SkillCard(
                            width: 236,
                            title: skill.title,
                            mentorName: skill.mentorName,
                            category: skill.category,
                            rating: skill.rating,
                            imageIcon:
                                SkillItem.iconForCategory(skill.category),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      SkillDetailScreen(skill: skill),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Available Opportunities',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  StreamBuilder<List<LearnRequest>>(
                    stream: _resolveOpportunitiesStream(),
                    builder: (context, oppSnap) {
                      final List<LearnRequest> opportunities =
                          (oppSnap.data ?? const [])
                              .where(_matchesMentorOpportunity)
                              .toList();

                      if (opportunities.isEmpty) {
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Text(
                              'No open opportunities listed yet.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: opportunities
                            .map(
                              (opp) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Card(
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 8,
                                    ),
                                    leading: CircleAvatar(
                                      backgroundColor:
                                          colorScheme.secondaryContainer,
                                      foregroundColor:
                                          colorScheme.onSecondaryContainer,
                                      child: const Icon(Icons.work_outline),
                                    ),
                                    title: Text(opp.skillTitle),
                                    subtitle: Text(
                                      '${opp.category} • ${opp.note.isNotEmpty ? opp.note : 'Open for collaboration'}',
                                    ),
                                    trailing: Chip(label: Text(opp.status)),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Learner Reviews',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  if (reviews.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          'No learner reviews yet.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    ...reviews.map(
                      (rev) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      rev.learnerName,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 16,
                                          color: Colors.amber,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          rev.rating.toStringAsFixed(1),
                                          style: theme.textTheme.labelMedium,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (rev.skillTitle.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    rev.skillTitle,
                                    style: theme.textTheme.labelMedium,
                                  ),
                                ],
                                if (rev.comment.trim().isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    rev.comment,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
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
