import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseConfig {
  static const bool useEmulators = bool.fromEnvironment(
    'USE_FIREBASE_EMULATORS',
    defaultValue: false,
  );

  static Future<void> configure() async {
    if (!useEmulators) return;

    final host = !kIsWeb &&
            defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';

    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );

    FirebaseFirestore.instance.useFirestoreEmulator(
      host,
      8081,
    );

    await FirebaseAuth.instance.useAuthEmulator(
      host,
      9099,
    );

    debugPrint('EchoBoard: Firebase Emulator Mode enabled');
  }
}