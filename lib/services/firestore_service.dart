import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔹 Simpan user ke Firestore
  Future<void> createUser({
    required String uid,
    required String email,
  }) async {
    final userDoc = _firestore.collection('users').doc(uid);

    final snapshot = await userDoc.get();

    // Kalau user belum ada → baru dibuat
    if (!snapshot.exists) {
      await userDoc.set({
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'profileImage': null,
      });
    }
  }

  Future<void> createPost({
  required Map<String, dynamic> postData,
    }) async {
      try {
        await _firestore.collection('posts').add({
          ...postData,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        throw Exception('Gagal simpan post ke Firestore: $e');
      }
    }

}