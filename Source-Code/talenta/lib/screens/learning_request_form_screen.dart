import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/learn_request.dart';
import '../models/skill_item.dart';
import '../providers/auth_provider.dart';
import '../repositories/request_repository.dart';

class LearningRequestFormScreen extends StatefulWidget {
  const LearningRequestFormScreen({
    super.key,
    required this.skill,
    this.onSubmitRequest,
  });

  final SkillItem skill;
  final Future<void> Function(LearnRequest request)? onSubmitRequest;

  @override
  State<LearningRequestFormScreen> createState() =>
      _LearningRequestFormScreenState();
}

class _LearningRequestFormScreenState extends State<LearningRequestFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _messageController = TextEditingController();

  String _selectedMethod = 'Video Call';
  bool _isSubmitting = false;

  static const List<({String label, IconData icon})> _methods = [
    (label: 'Video Call', icon: Icons.videocam_outlined),
    (label: 'In-Person', icon: Icons.groups_outlined),
    (label: 'Chat / Async', icon: Icons.chat_bubble_outline),
    (label: 'Workshop', icon: Icons.co_present_outlined),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final AppAuthProvider? auth = AuthScope.maybeOf(context);
      final String learnerUid = auth?.user?.uid ?? 'guest';
      final String learnerName =
          auth?.profile?.name.trim().isNotEmpty == true
              ? auth!.profile!.name.trim()
              : (auth?.user?.displayName?.trim().isNotEmpty == true
                  ? auth!.user!.displayName!.trim()
                  : 'Talenta Learner');

      final LearnRequest request = LearnRequest(
        id: '',
        skillId: widget.skill.id,
        skillTitle: widget.skill.title,
        mentorName: widget.skill.mentorName,
        mentorId: widget.skill.ownerId,
        category: widget.skill.category,
        learnerUid: learnerUid,
        learnerName: learnerName,
        note: _messageController.text.trim(),
        preferredMethod: _selectedMethod,
        createdAt: DateTime.now(),
      );

      if (widget.onSubmitRequest != null) {
        await widget.onSubmitRequest!(request);
      } else if (Firebase.apps.isNotEmpty) {
        await RequestRepository().createRequest(request);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Learning request sent to ${widget.skill.mentorName}.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Request'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.skill.title,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mentor: ${widget.skill.mentorName} • ${widget.skill.category}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Preferred Learning Method',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _methods.map((method) {
                        final bool selected = _selectedMethod == method.label;
                        return ChoiceChip(
                          avatar: Icon(
                            method.icon,
                            size: 18,
                            color: selected
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.primary,
                          ),
                          label: Text(method.label),
                          selected: selected,
                          onSelected: _isSubmitting
                              ? null
                              : (_) => setState(
                                    () => _selectedMethod = method.label,
                                  ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _messageController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Message',
                        hintText:
                            'Share your learning goals, experience level, and availability...',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        final String trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Please enter a message for the mentor';
                        }
                        if (trimmed.length < 10) {
                          return 'Message must be at least 10 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(Icons.send_outlined),
                      label: const Text('Submit Request'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
