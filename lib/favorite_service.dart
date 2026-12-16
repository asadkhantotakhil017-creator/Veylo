import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> addFavorite(String userId) async {
    final me = auth.currentUser;
    if (me == null) throw Exception('Login required');

    await db
        .collection('users')
        .doc(me.uid)
        .collection('favorites')
        .doc(userId)
        .set({
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(String userId) async {
    final me = auth.currentUser;
    if (me == null) throw Exception('Login required');

    await db
        .collection('users')
        .doc(me.uid)
        .collection('favorites')
        .doc(userId)
        .delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> favorites() {
    final me = auth.currentUser;
    if (me == null) return const Stream.empty();

    return db
        .collection('users')
        .doc(me.uid)
        .collection('favorites')
        .snapshots();
  }
}
