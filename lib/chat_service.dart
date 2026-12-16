
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  String getChatId(String otherId) {
    final ids = [auth.currentUser!.uid, otherId]..sort();
    return ids.join('_');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> messages(String otherId) {
    return db.collection('chats')
        .doc(getChatId(otherId))
        .collection('messages')
        .orderBy('createdAt')
        .snapshots();
  }

  Future<void> sendMessage(
    String otherId,
    String text,
  ) async {
    if (text.trim().isEmpty) return;

    final uid = auth.currentUser!.uid;
    final chat = db.collection('chats').doc(getChatId(otherId));

    await chat.set({
      'participants': [uid, otherId],
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await chat.collection('messages').add({
      'senderId': uid,
      'text': text.trim(),
      'type': 'text',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMessage(
    String otherId,
    String messageId,
  ) async {
    await db.collection('chats')
        .doc(getChatId(otherId))
        .collection('messages')
        .doc(messageId)
        .delete();
  }
}
