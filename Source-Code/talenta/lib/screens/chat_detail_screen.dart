import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/chat_thread.dart';
import '../providers/auth_provider.dart';
import '../repositories/chat_repository.dart';
import '../theme/app_theme.dart';

class ChatDetailScreen extends StatefulWidget {
  const ChatDetailScreen({
    super.key,
    required this.thread,
    this.currentUid,
    this.currentUserName,
    this.messagesStream,
    this.onSendMessage,
  });

  final ChatThread thread;
  final String? currentUid;
  final String? currentUserName;
  final Stream<List<ChatMessage>>? messagesStream;
  final Future<void> Function(ChatMessage message)? onSendMessage;

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;
  int _lastMessageCount = 0;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _resolveUid(BuildContext context) {
    return widget.currentUid ??
        AuthScope.maybeOf(context)?.user?.uid ??
        '';
  }

  String _resolveUserName(BuildContext context) {
    final AppAuthProvider? auth = AuthScope.maybeOf(context);
    return widget.currentUserName ??
        auth?.profile?.name ??
        auth?.user?.displayName ??
        'Talenta User';
  }

  String _otherParticipantName(String uid) {
    for (final MapEntry<String, String> entry
        in widget.thread.participantNames.entries) {
      if (entry.key != uid && entry.value.trim().isNotEmpty) {
        return entry.value;
      }
    }
    return 'Talenta Chat';
  }

  Stream<List<ChatMessage>> _resolveStream() {
    if (widget.messagesStream != null) return widget.messagesStream!;
    if (Firebase.apps.isEmpty) return Stream.value(const <ChatMessage>[]);
    return ChatRepository().watchMessages(widget.thread.id);
  }

  Future<void> _send() async {
    final String text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final String uid = _resolveUid(context);
    final String userName = _resolveUserName(context);
    final ChatMessage message = ChatMessage(
      id: '',
      senderId: uid,
      senderName: userName,
      text: text,
      sentAt: DateTime.now(),
    );

    _messageController.clear();
    setState(() => _isSending = true);
    try {
      if (widget.onSendMessage != null) {
        await widget.onSendMessage!(message);
      } else if (Firebase.apps.isNotEmpty) {
        await ChatRepository().sendMessage(
          chatId: widget.thread.id,
          message: message,
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send message.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final String uid = _resolveUid(context);
    final String partnerName = _otherParticipantName(uid);
    final String partnerInitial = partnerName.isNotEmpty
        ? partnerName.substring(0, 1).toUpperCase()
        : 'T';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
              child: Text(partnerInitial),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    partnerName,
                    style: theme.textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Active on Talenta',
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _resolveStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final List<ChatMessage> messages =
                    snapshot.data ?? const <ChatMessage>[];
                if (messages.length != _lastMessageCount) {
                  _lastMessageCount = messages.length;
                  _scrollToBottom();
                }
                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Say hello to $partnerName!',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final ChatMessage msg = messages[index];
                    final bool isMine = uid.isNotEmpty && msg.senderId == uid;
                    return _MessageBubble(
                      message: msg,
                      isMine: isMine,
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              border: Border(
                top: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    tooltip: 'Send message',
                    onPressed: _isSending ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMine,
  });

  final ChatMessage message;
  final bool isMine;

  String _formatTime(DateTime dt) {
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMine) ...[
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 4),
                child: Text(
                  message.senderName,
                  style: theme.textTheme.labelMedium,
                ),
              ),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: isMine
                    ? const LinearGradient(
                        colors: [
                          AppTheme.primarySeed,
                          AppTheme.secondaryPurple,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isMine ? null : colorScheme.surfaceContainerLow,
                border: isMine
                    ? null
                    : Border.all(color: colorScheme.outlineVariant),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMine ? 18 : 4),
                  bottomRight: Radius.circular(isMine ? 4 : 18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    message.text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: isMine ? Colors.white : colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.sentAt),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontSize: 11,
                      color: isMine
                          ? Colors.white.withValues(alpha: 0.8)
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
