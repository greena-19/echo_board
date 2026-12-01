import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import 'package:echo_board/firebase_options.dart';
import 'package:echo_board/utils/firebase_config.dart';
import 'package:echo_board/services/board_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Duplicate requests create exactly one message', (tester) async {
    if (!FirebaseConfig.useEmulators) {
      throw StateError('Run this test in emulator mode only.');
    }

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    await FirebaseConfig.configure();

    final auth = FirebaseAuth.instance;

    await auth.signInWithEmailAndPassword(
      email: 'test@echoboard.example',
      password: 'EchoTest123!',
    );

    final uid = auth.currentUser!.uid;
    final service = BoardService();

    final messageId = const Uuid().v4();
    final text = 'Idempotency test: $messageId';

    final messages = FirebaseFirestore.instance.collection('messages');

    final query = messages.where('text', isEqualTo: text);

    final before = await query.get(const GetOptions(source: Source.server));

    expect(before.docs.length, 0);

    debugPrint('Records before submission: ${before.docs.length}');
    debugPrint('Submitting request 1 and request 2...');
    debugPrint('Shared message ID: $messageId');

    await Future.wait([
      service.createMessage(messageId: messageId, text: text, authorUid: uid),
      service.createMessage(messageId: messageId, text: text, authorUid: uid),
    ]);

    final result = await query.get(const GetOptions(source: Source.server));

    debugPrint('Total requests: 2');
    debugPrint('Records created: ${result.docs.length}');

    expect(result.docs.length, 1);
    expect(result.docs.single.id, messageId);
    expect(result.docs.single.data()['authorUid'], uid);

    debugPrint('PASS: Duplicate requests created exactly one record.');
  });
}
