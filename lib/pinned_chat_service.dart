import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PinnedChatService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> pinChat(String chatId) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Login required');

    await db
        .collection('users')
        .doc(user.uid)
        .collection('pinnedChats')
        .doc(chatId)
        .set({
      'chatId': chatId,
      'pinnedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unpinChat(String chatId) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Login required');

    await db
        .collection('users')
        .doc(user.uid)
        .collection('pinnedChats')
        .doc(chatId)
        .delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> pinnedChats() {
    final user = auth.currentUser;
    if (user == null) return const Stream.empty();

    return db
        .collection('users')
        .doc(user.uid)
        .collection('pinnedChats')
        .snapshots();
  }
}
