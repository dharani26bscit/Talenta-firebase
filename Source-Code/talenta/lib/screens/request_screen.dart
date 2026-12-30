import 'package:material_ui/material_ui.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  String _filter = 'All';

  static const List<({String title, String from, String status})> _requests = [
    (title: 'Flutter Auth Integration', from: 'Maya Lin', status: 'Pending'),
    (title: 'Design System Review', from: 'Aarav Menon', status: 'Approved'),
    (title: 'Firestore Schema Setup', from: 'Liam Carter', status: 'Pending'),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final List<({String title, String from, String status})> visible = _requests
        .where((r) => _filter == 'All' || r.status == _filter)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 8,
            children: ['All', 'Pending', 'Approved'].map((status) {
              return ChoiceChip(
                label: Text(status),
                selected: _filter == status,
                onSelected: (_) => setState(() => _filter = status),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          ...visible.map(
            (req) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.secondaryContainer,
                    foregroundColor: colorScheme.onSecondaryContainer,
                    child: const Icon(Icons.assignment_outlined),
                  ),
                  title: Text(req.title),
                  subtitle: Text('From ${req.from}'),
                  trailing: Chip(label: Text(req.status)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
