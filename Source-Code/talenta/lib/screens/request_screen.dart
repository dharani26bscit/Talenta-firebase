import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/learn_request.dart';
import '../providers/auth_provider.dart';
import '../repositories/request_repository.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({
    super.key,
    this.requestsStream,
    this.onCreateRequest,
  });

  final Stream<List<LearnRequest>>? requestsStream;
  final Future<void> Function(LearnRequest request)? onCreateRequest;

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  String _filter = 'All';

  Stream<List<LearnRequest>> _resolveStream() {
    if (widget.requestsStream != null) return widget.requestsStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <LearnRequest>[]);
    return RequestRepository().watchRequests();
  }

  Future<void> _openNewRequestDialog() async {
    final LearnRequest? created = await showDialog<LearnRequest>(
      context: context,
      builder: (_) => _NewSkillRequestDialog(
        learnerUid: AuthScope.maybeOf(context)?.user?.uid ?? 'guest',
        learnerName: AuthScope.maybeOf(context)?.profile?.name ??
            AuthScope.maybeOf(context)?.user?.displayName ??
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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request'),
        actions: [
          IconButton(
            tooltip: 'Request a skill',
            onPressed: _openNewRequestDialog,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: ['All', 'Pending', 'Approved'].map((status) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(status),
                    selected: _filter == status,
                    onSelected: (_) => setState(() => _filter = status),
                  ),
                );
              }).toList(),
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
                final List<LearnRequest> visible = all
                    .where((r) => _filter == 'All' || r.status == _filter)
                    .toList();

                if (visible.isEmpty) {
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
                              Text(
                                all.isEmpty
                                    ? 'No learning requests yet.'
                                    : 'No $_filter requests found.',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              FilledButton.icon(
                                onPressed: _openNewRequestDialog,
                                icon: const Icon(Icons.add),
                                label: const Text('Request a Skill'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final LearnRequest req = visible[index];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.secondaryContainer,
                          foregroundColor: colorScheme.onSecondaryContainer,
                          child: const Icon(Icons.school_outlined),
                        ),
                        title: Text(req.skillTitle),
                        subtitle: Text(
                          '${req.category} • ${req.preferredMethod} • Mentor: ${req.mentorName}',
                        ),
                        trailing: Chip(label: Text(req.status)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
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
