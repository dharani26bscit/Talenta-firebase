import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/chat_thread.dart';
import '../providers/auth_provider.dart';
import '../repositories/chat_repository.dart';
import '../widgets/app_states.dart';
import 'chat_detail_screen.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({
    super.key,
    this.chatsStream,
    this.currentUid,
  });

  final Stream<List<ChatThread>>? chatsStream;
  final String? currentUid;

  Stream<List<ChatThread>> _resolveStream(BuildContext context) {
    if (chatsStream != null) return chatsStream!;
    final String uid = currentUid ?? AuthScope.maybeOf(context)?.user?.uid ?? '';
    if (Firebase.apps.isEmpty || uid.isEmpty) {
      return Stream.value(const <ChatThread>[]);
    }
    return ChatRepository().watchUserChats(uid);
  }

  String _otherParticipantName(ChatThread thread, String uid) {
    for (final MapEntry<String, String> entry
        in thread.participantNames.entries) {
      if (entry.key != uid && entry.value.trim().isNotEmpty) {
        return entry.value;
      }
    }
    return 'Talenta Chat';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final String uid = currentUid ?? AuthScope.maybeOf(context)?.user?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
      ),
      body: AppResponsiveBody(
        child: StreamBuilder<List<ChatThread>>(
          stream: _resolveStream(context),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const AppLoadingState(message: 'Loading chats...');
            }

            if (snapshot.hasError) {
              return const AppErrorState(
                message: 'Unable to load chats from Firestore.',
              );
            }

            final List<ChatThread> chats = snapshot.data ?? const <ChatThread>[];
            if (chats.isEmpty) {
              return const AppEmptyState(
                icon: Icons.chat_bubble_outline,
                title: 'No chats yet.',
                subtitle:
                    'A chat is automatically created when a learning request is accepted.',
              );
            }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: chats.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final ChatThread thread = chats[index];
              final String title = _otherParticipantName(thread, uid);
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(title.substring(0, 1).toUpperCase()),
                  ),
                  title: Text(title),
                  subtitle: Text(
                    thread.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatDetailScreen(
                          thread: thread,
                          currentUid: uid,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
          },
        ),
      ),
    );
  }
}
