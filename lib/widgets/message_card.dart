import 'package:flutter/material.dart';

import '../models/message_model.dart';
import '../utils/app_theme.dart';

class MessageCard extends StatelessWidget {
  final BoardMessage message;
  final bool isOwner;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const MessageCard({
    super.key,
    required this.message,
    required this.isOwner,
    required this.onEdit,
    required this.onDelete,
  });

  String formatDate(DateTime? date) {
    if (date == null) return 'Sending...';

    final local = date.toLocal();

    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;

    final minute = local.minute.toString().padLeft(2, '0');

    final period = local.hour >= 12 ? 'PM' : 'AM';

    return '${local.month}/${local.day}/${local.year}'
        ' • $hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final initial = message.authorName.isEmpty
        ? '?'
        : message.authorName.characters.first.toUpperCase();

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  child: Text(initial),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        formatDate(message.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isOwner)
                  PopupMenuButton<String>(
                    tooltip: 'Message options',
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 10),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: Colors.red),
                            SizedBox(width: 10),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              message.text,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            if (message.editedAt != null) ...[
              const SizedBox(height: 10),
              Text(
                'Edited • ${formatDate(message.editedAt)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (message.hasPendingWrites) ...[
              const SizedBox(height: 8),
              const Text(
                'Waiting to sync...',
                style: TextStyle(fontSize: 12, color: Colors.orange),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
