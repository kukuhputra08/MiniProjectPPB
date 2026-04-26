import 'package:firebase_auth/firebase_auth.dart';

import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  /// REGISTER USER
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = credential.user;

      if (user != null) {
        await _firestoreService.createUser(
          uid: user.uid,
          email: user.email ?? email,
        );
      }

      return credential;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw Exception('Register gagal: $e');
    }
  }

  /// LOGIN USER
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = credential.user;

      if (user != null) {
        await _firestoreService.createUser(
          uid: user.uid,
          email: user.email ?? email,
        );
      }

      return credential;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw Exception('Login gagal: $e');
    }
  }

  /// LOGOUT USER
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw Exception('Logout gagal: $e');
    }
  }

  /// GET CURRENT USER
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// STREAM AUTH STATE
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }
}