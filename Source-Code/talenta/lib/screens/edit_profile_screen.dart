import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../repositories/user_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.profile,
    this.onSaveProfile,
  });

  final UserProfile profile;
  final Future<void> Function(UserProfile updatedProfile)? onSaveProfile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController =
      TextEditingController(text: widget.profile.name);
  late final TextEditingController _bioController =
      TextEditingController(text: widget.profile.bio);
  final TextEditingController _offeredController = TextEditingController();
  final TextEditingController _learningController = TextEditingController();

  late final List<String> _skillsOffered =
      List<String>.from(widget.profile.skillsOffered);
  late final List<String> _skillsLearning =
      List<String>.from(widget.profile.skillsLearning);
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _offeredController.dispose();
    _learningController.dispose();
    super.dispose();
  }

  void _addSkill(TextEditingController controller, List<String> target) {
    final String value = controller.text.trim();
    if (value.isEmpty) return;
    if (!target.any((s) => s.toLowerCase() == value.toLowerCase())) {
      setState(() => target.add(value));
    }
    controller.clear();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Include any pending text typed into the skill inputs.
    _addSkill(_offeredController, _skillsOffered);
    _addSkill(_learningController, _skillsLearning);

    final UserProfile updated = widget.profile.copyWith(
      name: _nameController.text.trim(),
      bio: _bioController.text.trim(),
      skillsOffered: List<String>.from(_skillsOffered),
      skillsLearning: List<String>.from(_skillsLearning),
    );

    setState(() => _isSaving = true);
    try {
      if (widget.onSaveProfile != null) {
        await widget.onSaveProfile!(updated);
      } else if (Firebase.apps.isNotEmpty) {
        await UserRepository().saveUserProfile(updated);
        await FirebaseAuth.instance.currentUser?.updateDisplayName(updated.name);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
      Navigator.of(context).pop(updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update profile.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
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
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        final String trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Please enter your name';
                        }
                        if (trimmed.length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bioController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Bio',
                        hintText: 'Share your background and interests...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SkillTagEditor(
                      title: 'Skills Offered',
                      hintText: 'Add a skill you teach...',
                      controller: _offeredController,
                      items: _skillsOffered,
                      onAdd: () =>
                          _addSkill(_offeredController, _skillsOffered),
                      onRemove: (item) =>
                          setState(() => _skillsOffered.remove(item)),
                    ),
                    const SizedBox(height: 20),
                    _SkillTagEditor(
                      title: 'Skills Learning',
                      hintText: 'Add a skill you want to learn...',
                      controller: _learningController,
                      items: _skillsLearning,
                      onAdd: () =>
                          _addSkill(_learningController, _skillsLearning),
                      onRemove: (item) =>
                          setState(() => _skillsLearning.remove(item)),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Save Changes'),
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

class _SkillTagEditor extends StatelessWidget {
  const _SkillTagEditor({
    required this.title,
    required this.hintText,
    required this.controller,
    required this.items,
    required this.onAdd,
    required this.onRemove,
  });

  final String title;
  final String hintText;
  final TextEditingController controller;
  final List<String> items;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onSubmitted: (_) => onAdd(),
                decoration: InputDecoration(hintText: hintText),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: onAdd,
              child: const Text('Add'),
            ),
          ],
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map(
                  (item) => InputChip(
                    label: Text(item),
                    onDeleted: () => onRemove(item),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}
