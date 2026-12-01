import 'package:cloud_firestore/cloud_firestore.dart';

class BoardMessage {
  final String id;
  final String text;
  final String authorUid;
  final String authorName;
  final DateTime? createdAt;
  final DateTime? editedAt;
  final int schemaVersion;
  final bool hasPendingWrites;

  const BoardMessage({
    required this.id,
    required this.text,
    required this.authorUid,
    required this.authorName,
    required this.createdAt,
    this.editedAt,
    this.schemaVersion = 2,
    this.hasPendingWrites = false,
  });

  factory BoardMessage.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;

    return BoardMessage(
      id: doc.id,
      text: data['text'] as String? ?? '',
      authorUid: data['authorUid'] as String? ?? '',
      authorName: data['authorName'] as String? ?? 'Unknown',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      editedAt: (data['editedAt'] as Timestamp?)?.toDate(),
      schemaVersion: data['schemaVersion'] as int? ?? 1,
      hasPendingWrites: doc.metadata.hasPendingWrites,
    );
  }
}
