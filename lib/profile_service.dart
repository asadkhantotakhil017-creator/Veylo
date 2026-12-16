
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> updateProfile({
    required String name,
    String? bio,
  }) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Login required');

    await db.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'bio': bio?.trim() ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> myProfile() {
    final user = auth.currentUser;
    if (user == null) {
      throw Exception('Login required');
    }

    return db.collection('users').doc(user.uid).snapshots();
  }

  Future<void> logout() async {
    await auth.signOut();
  }
}
