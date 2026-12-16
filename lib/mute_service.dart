import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MuteService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> muteUser(String userId) async {
    final me = auth.currentUser;
    if (me == null) throw Exception('Login required');

    await db.collection('users').doc(me.uid)
        .collection('mutedUsers').doc(userId).set({
      'userId': userId,
      'mutedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unmuteUser(String userId) async {
    final me = auth.currentUser;
    if (me == null) throw Exception('Login required');

    await db.collection('users').doc(me.uid)
        .collection('mutedUsers').doc(userId).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> mutedUsers() {
    final me = auth.currentUser;
    if (me == null) return const Stream.empty();

    return db.collection('users').doc(me.uid)
        .collection('mutedUsers').snapshots();
  }
}
