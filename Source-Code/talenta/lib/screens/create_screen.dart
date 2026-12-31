import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/skill_item.dart';
import '../providers/auth_provider.dart';
import '../repositories/skill_repository.dart';
import '../widgets/app_states.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedCategory = 'Technology';
  bool _isSubmitting = false;

  static const List<({String label, IconData icon})> _categories = [
    (label: 'Technology', icon: Icons.memory_rounded),
    (label: 'Art', icon: Icons.palette_outlined),
    (label: 'Music', icon: Icons.music_note_rounded),
    (label: 'Language', icon: Icons.translate_rounded),
    (label: 'Fitness', icon: Icons.fitness_center_rounded),
    (label: 'Business', icon: Icons.business_center_outlined),
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final String title = _titleController.text.trim();
      final String description = _descriptionController.text.trim();

      if (Firebase.apps.isNotEmpty) {
        final AppAuthProvider? auth = AuthScope.maybeOf(context);
        final String mentorName =
            auth?.profile?.name.trim().isNotEmpty == true
                ? auth!.profile!.name.trim()
                : (auth?.user?.displayName?.trim().isNotEmpty == true
                    ? auth!.user!.displayName!.trim()
                    : 'Talenta Mentor');

        await SkillRepository().addSkill(
          SkillItem(
            id: '',
            title: title,
            mentorName: mentorName,
            category: _selectedCategory,
            rating: 5.0,
            ownerId: auth?.user?.uid ?? '',
            description: description,
            createdAt: DateTime.now(),
          ),
        );
      }

      if (!mounted) return;
      _titleController.clear();
      _descriptionController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Published "$title" in $_selectedCategory.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to publish skill. Please try again.'),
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
        title: const Text('Create'),
      ),
      body: AppResponsiveBody(
        maxWidth: 680,
        child: ListView(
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
                      'Submit a Skill',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Share your expertise with the Talenta community.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Category',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((category) {
                        final bool selected =
                            _selectedCategory == category.label;
                        return ChoiceChip(
                          avatar: Icon(
                            category.icon,
                            size: 18,
                            color: selected
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.primary,
                          ),
                          label: Text(category.label),
                          selected: selected,
                          onSelected: _isSubmitting
                              ? null
                              : (_) => setState(
                                    () => _selectedCategory = category.label,
                                  ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Skill Title',
                        hintText: 'e.g. Flutter State Management',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (value) {
                        final String trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Please enter a skill title';
                        }
                        if (trimmed.length < 3) {
                          return 'Title must be at least 3 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText:
                            'Describe what learners will gain and session format...',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        final String trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Please enter a description';
                        }
                        if (trimmed.length < 10) {
                          return 'Description must be at least 10 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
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
                          : const Icon(Icons.publish_outlined),
                      label: const Text('Publish Skill'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
