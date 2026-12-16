import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TypingService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> setTyping(String chatId, bool typing) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Login required');

    await db.collection('chats').doc(chatId)
        .collection('typing').doc(user.uid).set({
      'isTyping': typing,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchTyping(
    String chatId,
  ) {
    return db.collection('chats').doc(chatId)
        .collection('typing')
        .snapshots();
  }
}
