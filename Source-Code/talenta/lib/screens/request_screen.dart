import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/learn_request.dart';
import '../models/skill_review.dart';
import '../providers/auth_provider.dart';
import '../repositories/request_repository.dart';
import '../repositories/review_repository.dart';
import 'chats_screen.dart';
import 'notifications_screen.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({
    super.key,
    this.requestsStream,
    this.onCreateRequest,
    this.onUpdateStatus,
    this.onSubmitReview,
    this.currentUid,
    this.currentUserName,
  });

  final Stream<List<LearnRequest>>? requestsStream;
  final Future<void> Function(LearnRequest request)? onCreateRequest;
  final Future<void> Function(String requestId, String status)? onUpdateStatus;
  final Future<void> Function(SkillReview review)? onSubmitReview;
  final String? currentUid;
  final String? currentUserName;

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  String _filter = 'All';

  static const List<String> _filters = [
    'All',
    'Pending',
    'Accepted',
    'Rejected',
    'Completed',
  ];

  Stream<List<LearnRequest>> _resolveStream() {
    if (widget.requestsStream != null) return widget.requestsStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <LearnRequest>[]);
    return RequestRepository().watchRequests();
  }

  Future<void> _openNewRequestDialog() async {
    final AppAuthProvider? auth = AuthScope.maybeOf(context);
    final LearnRequest? created = await showDialog<LearnRequest>(
      context: context,
      builder: (_) => _NewSkillRequestDialog(
        learnerUid: widget.currentUid ?? auth?.user?.uid ?? 'guest',
        learnerName: widget.currentUserName ??
            auth?.profile?.name ??
            auth?.user?.displayName ??
            'Talenta Learner',
      ),
    );

    if (created == null || !mounted) return;

    try {
      if (widget.onCreateRequest != null) {
        await widget.onCreateRequest!(created);
      } else if (Firebase.apps.isNotEmpty) {
        await RequestRepository().createRequest(created);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Requested to learn "${created.skillTitle}".'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save request. Please try again.'),
        ),
      );
    }
  }

  Future<void> _updateStatus({
    required LearnRequest req,
    required RequestStatus nextStatus,
    required String actorUid,
    required String actorName,
  }) async {
    if (!req.isAuthorizedForTransition(
      next: nextStatus,
      actorUid: actorUid,
      actorName: actorName,
    )) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You are not authorized to perform this update.'),
        ),
      );
      return;
    }

    try {
      if (widget.onUpdateStatus != null) {
        await widget.onUpdateStatus!(req.id, nextStatus.label);
      } else if (Firebase.apps.isNotEmpty) {
        await RequestRepository().updateRequestStatus(
          request: req,
          nextStatus: nextStatus,
          actorUid: actorUid,
          actorName: actorName,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request marked as ${nextStatus.label}.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update request status.')),
      );
    }
  }

  Future<void> _rateAndReview(
    LearnRequest req,
    String uid,
    String userName,
  ) async {
    final ({double rating, String comment})? result =
        await showDialog<({double rating, String comment})>(
      context: context,
      builder: (_) => _RateReviewDialog(
        skillTitle: req.skillTitle,
        mentorName: req.mentorName,
      ),
    );

    if (result == null || !mounted) return;

    final SkillReview review = SkillReview(
      id: req.id,
      requestId: req.id,
      skillId: req.skillId,
      skillTitle: req.skillTitle,
      mentorId: req.mentorId,
      mentorName: req.mentorName,
      learnerUid: uid.isNotEmpty ? uid : req.learnerUid,
      learnerName: userName.isNotEmpty ? userName : req.learnerName,
      rating: result.rating,
      comment: result.comment,
      createdAt: DateTime.now(),
    );

    try {
      if (widget.onSubmitReview != null) {
        await widget.onSubmitReview!(review);
      } else if (Firebase.apps.isNotEmpty) {
        await ReviewRepository().submitReview(review);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Submitted ${result.rating.toStringAsFixed(0)}★ review for ${req.mentorName}.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not submit review.')),
      );
    }
  }

  bool _isSentByMe(LearnRequest req, String uid) {
    if (uid.isEmpty) return true;
    return req.isLearner(uid);
  }

  bool _isReceivedByMe(LearnRequest req, String uid, String name) {
    return req.isMentor(uid: uid, userName: name);
  }

  bool _matchesFilter(LearnRequest req) {
    if (_filter == 'All') return true;
    return req.statusEnum.label == _filter;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppAuthProvider? auth = AuthScope.maybeOf(context);
    final String uid = widget.currentUid ?? auth?.user?.uid ?? '';
    final String userName = (widget.currentUserName ??
            auth?.profile?.name ??
            auth?.user?.displayName ??
            '')
        .trim();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Request'),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_outlined),
            ),
            IconButton(
              tooltip: 'Chats',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ChatsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline),
            ),
            IconButton(
              tooltip: 'Request a skill',
              onPressed: _openNewRequestDialog,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Sent'),
              Tab(text: 'Received'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final String status = _filters[index];
                    return ChoiceChip(
                      label: Text(status),
                      selected: _filter == status,
                      onSelected: (_) => setState(() => _filter = status),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<LearnRequest>>(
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
                        child: Text(
                          'Unable to load requests from Firestore.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    );
                  }

                  final List<LearnRequest> all = snapshot.data ?? const [];
                  final List<LearnRequest> sent = all
                      .where((r) => _isSentByMe(r, uid) && _matchesFilter(r))
                      .toList();
                  final List<LearnRequest> received = all
                      .where((r) =>
                          _isReceivedByMe(r, uid, userName) &&
                          _matchesFilter(r))
                      .toList();

                  return TabBarView(
                    children: [
                      _RequestList(
                        requests: sent,
                        emptyTitle: 'No sent requests yet.',
                        isReceivedTab: false,
                        currentUid: uid,
                        currentUserName: userName,
                        onOpenNewRequest: _openNewRequestDialog,
                        onUpdateStatus: (req, next) => _updateStatus(
                          req: req,
                          nextStatus: next,
                          actorUid: uid,
                          actorName: userName,
                        ),
                        onRateAndReview: (req) =>
                            _rateAndReview(req, uid, userName),
                      ),
                      _RequestList(
                        requests: received,
                        emptyTitle: 'No received requests yet.',
                        isReceivedTab: true,
                        currentUid: uid,
                        currentUserName: userName,
                        onOpenNewRequest: _openNewRequestDialog,
                        onUpdateStatus: (req, next) => _updateStatus(
                          req: req,
                          nextStatus: next,
                          actorUid: uid,
                          actorName: userName,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({
    required this.requests,
    required this.emptyTitle,
    required this.isReceivedTab,
    required this.currentUid,
    required this.currentUserName,
    required this.onOpenNewRequest,
    required this.onUpdateStatus,
    this.onRateAndReview,
  });

  final List<LearnRequest> requests;
  final String emptyTitle;
  final bool isReceivedTab;
  final String currentUid;
  final String currentUserName;
  final VoidCallback onOpenNewRequest;
  final void Function(LearnRequest req, RequestStatus status) onUpdateStatus;
  final ValueChanged<LearnRequest>? onRateAndReview;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    if (requests.isEmpty) {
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
                    Icons.inbox_outlined,
                    size: 36,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(emptyTitle, style: theme.textTheme.titleMedium),
                  if (!isReceivedTab) ...[
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: onOpenNewRequest,
                      icon: const Icon(Icons.add),
                      label: const Text('Request a Skill'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      itemCount: requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final LearnRequest req = requests[index];
        final bool canDecide = req.canAcceptOrReject(
          uid: currentUid,
          userName: currentUserName,
        );
        final bool canComplete = req.canMarkCompleted(
          uid: currentUid,
          userName: currentUserName,
        );
        final bool canReview = !isReceivedTab &&
            req.statusEnum == RequestStatus.completed &&
            (currentUid.isEmpty || req.isLearner(currentUid)) &&
            onRateAndReview != null;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colorScheme.secondaryContainer,
                      foregroundColor: colorScheme.onSecondaryContainer,
                      child: Icon(
                        isReceivedTab
                            ? Icons.call_received_rounded
                            : Icons.call_made_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            req.skillTitle,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isReceivedTab
                                ? 'From ${req.learnerName} • ${req.preferredMethod}'
                                : 'Mentor: ${req.mentorName} • ${req.preferredMethod}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Chip(label: Text(req.statusEnum.label)),
                  ],
                ),
                if (req.note.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(req.note, style: theme.textTheme.bodyMedium),
                ],
                if (canDecide || canComplete || canReview) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (canDecide) ...[
                        OutlinedButton(
                          onPressed: () =>
                              onUpdateStatus(req, RequestStatus.rejected),
                          child: const Text('Reject'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () =>
                              onUpdateStatus(req, RequestStatus.accepted),
                          child: const Text('Accept'),
                        ),
                      ] else if (canComplete)
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              onUpdateStatus(req, RequestStatus.completed),
                          icon: const Icon(Icons.task_alt_rounded, size: 18),
                          label: const Text('Mark Completed'),
                        )
                      else if (canReview)
                        FilledButton.tonalIcon(
                          onPressed: () => onRateAndReview!(req),
                          icon: const Icon(Icons.star_outline_rounded, size: 18),
                          label: const Text('Rate & Review'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NewSkillRequestDialog extends StatefulWidget {
  const _NewSkillRequestDialog({
    required this.learnerUid,
    required this.learnerName,
  });

  final String learnerUid;
  final String learnerName;

  @override
  State<_NewSkillRequestDialog> createState() => _NewSkillRequestDialogState();
}

class _NewSkillRequestDialogState extends State<_NewSkillRequestDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _skillController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  String _category = 'Technology';
  String _method = 'Video Call';

  static const List<String> _categories = [
    'Technology',
    'Art',
    'Music',
    'Language',
    'Fitness',
    'Business',
  ];

  static const List<String> _methods = [
    'Video Call',
    'In-Person',
    'Chat / Async',
    'Workshop',
  ];

  @override
  void dispose() {
    _skillController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Request a Skill'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _skillController,
                decoration: const InputDecoration(
                  labelText: 'Skill to Learn',
                  hintText: 'e.g. Conversational French',
                ),
                validator: (value) {
                  final String trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Please enter a skill name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories
                    .map(
                      (c) => DropdownMenuItem<String>(value: c, child: Text(c)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: const InputDecoration(
                  labelText: 'Preferred Learning Method',
                ),
                items: _methods
                    .map(
                      (m) => DropdownMenuItem<String>(value: m, child: Text(m)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _method = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _messageController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  hintText: 'What would you like to learn?',
                ),
                validator: (value) {
                  final String trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Please enter a message';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(
                LearnRequest(
                  id: '',
                  skillId: '',
                  skillTitle: _skillController.text.trim(),
                  mentorName: 'Open Mentor',
                  category: _category,
                  learnerUid: widget.learnerUid,
                  learnerName: widget.learnerName,
                  note: _messageController.text.trim(),
                  preferredMethod: _method,
                  createdAt: DateTime.now(),
                ),
              );
            }
          },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}


class _RateReviewDialog extends StatefulWidget {
  const _RateReviewDialog({
    required this.skillTitle,
    required this.mentorName,
  });

  final String skillTitle;
  final String mentorName;

  @override
  State<_RateReviewDialog> createState() => _RateReviewDialogState();
}

class _RateReviewDialogState extends State<_RateReviewDialog> {
  final TextEditingController _commentController = TextEditingController();
  int _selectedStars = 5;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Rate & Review'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How was "${widget.skillTitle}" with ${widget.mentorName}?',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(5, (index) {
                final int star = index + 1;
                final bool filled = star <= _selectedStars;
                return IconButton(
                  tooltip: '$star stars',
                  onPressed: () => setState(() => _selectedStars = star),
                  icon: Icon(
                    filled ? Icons.star_rounded : Icons.star_border_rounded,
                    color: Colors.amber,
                    size: 30,
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Review',
                hintText: 'Share what you learned or appreciated...',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            rating: _selectedStars.toDouble(),
            comment: _commentController.text.trim(),
          )),
          child: const Text('Submit Review'),
        ),
      ],
    );
  }
}
