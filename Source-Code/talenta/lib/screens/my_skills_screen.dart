import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/skill_item.dart';
import '../providers/auth_provider.dart';
import '../repositories/skill_repository.dart';
import 'skill_detail_screen.dart';

class MySkillsScreen extends StatefulWidget {
  const MySkillsScreen({
    super.key,
    this.skillsStream,
    this.onUpdateSkill,
    this.onDeleteSkill,
  });

  final Stream<List<SkillItem>>? skillsStream;
  final Future<void> Function(SkillItem skill)? onUpdateSkill;
  final Future<void> Function(String skillId)? onDeleteSkill;

  @override
  State<MySkillsScreen> createState() => _MySkillsScreenState();
}

class _MySkillsScreenState extends State<MySkillsScreen> {
  static const List<String> _categories = [
    'Technology',
    'Art',
    'Music',
    'Language',
    'Fitness',
    'Business',
  ];

  Stream<List<SkillItem>> _resolveStream(BuildContext context) {
    if (widget.skillsStream != null) return widget.skillsStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <SkillItem>[]);
    final String uid = AuthScope.maybeOf(context)?.user?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const <SkillItem>[]);
    return SkillRepository().watchUserSkills(uid);
  }

  Future<void> _editSkill(SkillItem skill) async {
    final SkillItem? updated = await showDialog<SkillItem>(
      context: context,
      builder: (_) => _EditSkillDialog(
        skill: skill,
        categories: _categories,
      ),
    );

    if (updated == null || !mounted) return;

    try {
      if (widget.onUpdateSkill != null) {
        await widget.onUpdateSkill!(updated);
      } else if (Firebase.apps.isNotEmpty) {
        await SkillRepository().updateSkill(updated);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated "${updated.title}".')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update skill.')),
      );
    }
  }

  Future<void> _deleteSkill(SkillItem skill) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Skill'),
          content: Text(
            'Are you sure you want to delete "${skill.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      if (widget.onDeleteSkill != null) {
        await widget.onDeleteSkill!(skill.id);
      } else if (Firebase.apps.isNotEmpty) {
        await SkillRepository().deleteSkill(skill.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "${skill.title}".')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete skill.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Published Skills'),
      ),
      body: StreamBuilder<List<SkillItem>>(
        stream: _resolveStream(context),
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
                  'Unable to load your published skills.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            );
          }

          final List<SkillItem> skills = snapshot.data ?? const [];
          if (skills.isEmpty) {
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
                          Icons.workspace_premium_outlined,
                          size: 36,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No published skills yet.',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Skills you publish in the Create tab will appear here.',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: skills.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final SkillItem skill = skills[index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Icon(SkillItem.iconForCategory(skill.category)),
                  ),
                  title: Text(skill.title),
                  subtitle: Text('${skill.category} • ${skill.rating.toStringAsFixed(1)} ★'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SkillDetailScreen(skill: skill),
                      ),
                    );
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit skill',
                        onPressed: () => _editSkill(skill),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Delete skill',
                        onPressed: () => _deleteSkill(skill),
                        icon: Icon(
                          Icons.delete_outline,
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


class _EditSkillDialog extends StatefulWidget {
  const _EditSkillDialog({
    required this.skill,
    required this.categories,
  });

  final SkillItem skill;
  final List<String> categories;

  @override
  State<_EditSkillDialog> createState() => _EditSkillDialogState();
}

class _EditSkillDialogState extends State<_EditSkillDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController =
      TextEditingController(text: widget.skill.title);
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.skill.description);
  late String _selectedCategory =
      widget.categories.contains(widget.skill.category)
          ? widget.skill.category
          : widget.categories.first;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Skill'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Skill Title',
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
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: widget.categories.map((cat) {
                  return ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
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
                widget.skill.copyWith(
                  title: _titleController.text.trim(),
                  category: _selectedCategory,
                  description: _descriptionController.text.trim(),
                ),
              );
            }
          },
          child: const Text('Save Changes'),
        ),
      ],
    );
  }
}
