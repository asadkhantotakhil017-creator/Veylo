
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BlockService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> blockUser(String userId) async {
    final uid = auth.currentUser!.uid;

    await db.collection('users')
        .doc(uid)
        .collection('blockedUsers')
        .doc(userId)
        .set({
      'blockedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unblockUser(String userId) async {
    final uid = auth.currentUser!.uid;

    await db.collection('users')
        .doc(uid)
        .collection('blockedUsers')
        .doc(userId)
        .delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> blockedUsers() {
    final uid = auth.currentUser!.uid;

    return db.collection('users')
        .doc(uid)
        .collection('blockedUsers')
        .snapshots();
  }
}
