import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import '../models/message_model.dart';

class BoardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _messages =>
      _firestore.collection('messages');

  Future<void> saveUserRecord(AppUser user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<Map<String, dynamic>?> getUserRecord(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();

    return document.data();
  }

  Stream<List<BoardMessage>> watchMessages() {
    return _messages
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => snapshot.docs.map(BoardMessage.fromFirestore).toList(),
        );
  }

  String _validateText(String text) {
    final cleaned = text.trim();

    if (cleaned.isEmpty || cleaned.length > 500) {
      throw ArgumentError('Messages must contain 1–500 characters.');
    }

    return cleaned;
  }

  Future<void> createMessage({
    required String messageId,
    required String text,
    required String authorUid,
  }) async {
    final cleaned = _validateText(text);
    final reference = _messages.doc(messageId);

    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(reference);

      if (existing.exists) {
        if (existing.data()?['authorUid'] != authorUid ||
            existing.data()?['text'] != cleaned) {
          throw StateError('Message ID conflict.');
        }
        return;
      }

      final profile = await transaction.get(
        _firestore.collection('users').doc(authorUid),
      );

      final data = profile.data();

      if (data == null) {
        throw StateError('User profile not found.');
      }

      final authorName = '${data['firstName']} ${data['lastName']}';

      transaction.set(reference, {
        'text': cleaned,
        'authorUid': authorUid,
        'authorName': authorName,
        'createdAt': FieldValue.serverTimestamp(),
        'editedAt': null,
        'schemaVersion': 2,
      });
    });
  }

  Future<void> updateMessage({
    required String messageId,
    required String text,
  }) async {
    await _messages.doc(messageId).update({
      'text': _validateText(text),
      'editedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMessage(String messageId) async {
    await _messages.doc(messageId).delete();
  }
}
