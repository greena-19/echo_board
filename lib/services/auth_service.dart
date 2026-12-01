import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import 'board_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final BoardService _boardService = BoardService();

  User? get currentUser => _auth.currentUser;

  late final Stream<User?> authStateChanges = _auth.authStateChanges();

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    try {
      await user.updateDisplayName('${firstName.trim()} ${lastName.trim()}');

      await _boardService.saveUserRecord(
        AppUser(
          uid: user.uid,
          firstName: firstName.trim(),
          lastName: lastName.trim(),
        ),
      );
    } catch (_) {
      try {
        await user.delete();
      } finally {
        await _auth.signOut();
      }
      rethrow;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  static String errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Please choose a stronger password.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'network-request-failed':
          return 'Check your internet connection.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return 'Authentication failed. Please try again.';
      }
    }

    return 'Something went wrong. Please try again.';
  }
}
