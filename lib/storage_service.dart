
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StorageService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> saveFileMessage({
    required String receiverId,
    required String fileUrl,
    required String fileName,
    required String fileType,
  }) async {
    final uid = auth.currentUser!.uid;
    final ids = [uid, receiverId]..sort();
    final chatId = ids.join('_');

    await db.collection('chats').doc(chatId)
        .collection('messages').add({
      'senderId': uid,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'type': fileType,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
