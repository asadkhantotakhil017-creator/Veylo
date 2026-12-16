
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> sendNotification({
    required String receiverId,
    required String title,
    required String body,
    String type = 'message',
  }) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Login required');

    await db.collection('notifications').add({
      'receiverId': receiverId,
      'senderId': user.uid,
      'title': title,
      'body': body,
      'type': type,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> myNotifications() {
    final user = auth.currentUser;
    if (user == null) return const Stream.empty();

    return db.collection('notifications')
        .where('receiverId', isEqualTo: user.uid)
        .snapshots();
  }

  Future<void> markAsRead(String id) async {
    await db.collection('notifications').doc(id).update({
      'read': true,
    });
  }
}
