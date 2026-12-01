import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/message_model.dart';
import '../services/auth_service.dart';
import '../services/board_service.dart';
import '../widgets/message_card.dart';
import '../widgets/message_input.dart';
import '../utils/app_theme.dart';

class BoardScreen extends StatefulWidget {
  final AuthService authService;

  const BoardScreen({super.key, required this.authService});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final BoardService _boardService = BoardService();

  final TextEditingController _messageController = TextEditingController();

  late Stream<List<BoardMessage>> _messageStream;

  bool _isSending = false;
  bool _isMutating = false;

  String? _pendingMessageId;
  String? _pendingText;

  @override
  void initState() {
    super.initState();
    _messageStream = _boardService.watchMessages();
  }

  void _showMessage(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendMessage() async {
    if (_isSending) return;

    final text = _messageController.text.trim();
    final user = widget.authService.currentUser;

    if (text.isEmpty) {
      _showMessage('Please enter a message.');
      return;
    }

    if (text.length > 500) {
      _showMessage('Message cannot exceed 500 characters.');
      return;
    }

    if (user == null) {
      _showMessage('Please sign in again.');
      return;
    }

    if (_pendingMessageId == null || _pendingText != text) {
      _pendingMessageId = const Uuid().v4();
      _pendingText = text;
    }

    setState(() => _isSending = true);

    try {
      await _boardService.createMessage(
        messageId: _pendingMessageId!,
        text: text,
        authorUid: user.uid,
      );

      if (!mounted) return;

      _messageController.clear();
      _pendingMessageId = null;
      _pendingText = null;

      _showMessage('Message posted successfully!');
    } catch (_) {
      _showMessage('Unable to post. Check your connection and retry.');
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<void> _editMessage(BoardMessage message) async {
    if (_isMutating) return;

    final controller = TextEditingController(text: message.text);

    final formKey = GlobalKey<FormState>();

    final updatedText = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Message'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            maxLength: 500,
            minLines: 2,
            maxLines: 5,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Message cannot be empty';
              }
              return null;
            },
            decoration: const InputDecoration(hintText: 'Update your message'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    // Allow the dialog's closing animation to finish
    // before disposing its text controller.
    Future<void>.delayed(const Duration(milliseconds: 500), controller.dispose);

    if (!mounted ||
        updatedText == null ||
        updatedText == message.text ||
        _isMutating) {
      return;
    }

    setState(() => _isMutating = true);

    try {
      await _boardService.updateMessage(
        messageId: message.id,
        text: updatedText,
      );

      _showMessage('Message updated successfully!');
    } catch (_) {
      _showMessage('Unable to update message.');
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _deleteMessage(BoardMessage message) async {
    if (_isMutating) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Message?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _isMutating) {
      return;
    }

    setState(() => _isMutating = true);

    try {
      await _boardService.deleteMessage(message.id);
      _showMessage('Message deleted successfully!');
    } catch (_) {
      _showMessage('Unable to delete message.');
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _logout() async {
    try {
      await widget.authService.signOut();
    } catch (_) {
      _showMessage('Unable to sign out.');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EchoBoard'),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            onPressed: _isSending || _isMutating ? null : _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7251CE), Color(0xFF9C83E8)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${user?.displayName ?? 'Member'}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Connect. Share. Stay Updated.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 18, 16, 8),
            child: Row(
              children: [
                Icon(Icons.forum_outlined, color: AppTheme.primary),
                SizedBox(width: 8),
                Text(
                  'Community Board',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          if (_isMutating) const LinearProgressIndicator(),
          Expanded(
            child: StreamBuilder<List<BoardMessage>>(
              stream: _messageStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 55,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(height: 16),
                          const Text('Unable to load messages.'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _messageStream = _boardService.watchMessages();
                              });
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 70,
                          color: AppTheme.primary,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No messages yet',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('Be the first to start a conversation!'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];

                    return MessageCard(
                      key: ValueKey(message.id),
                      message: message,
                      isOwner: message.authorUid == user?.uid,
                      onEdit: () => _editMessage(message),
                      onDelete: () => _deleteMessage(message),
                    );
                  },
                );
              },
            ),
          ),
          MessageInput(
            controller: _messageController,
            isSending: _isSending,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }
}
