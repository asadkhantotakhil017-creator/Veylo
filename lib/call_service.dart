
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CallService {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  Future<String> createCall({
    required String receiverId,
    required bool video,
  }) async {
    final user = auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    final call = db.collection('calls').doc();

    await call.set({
      'callerId': user.uid,
      'receiverId': receiverId,
      'type': video ? 'video' : 'audio',
      'status': 'ringing',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return call.id;
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> listenCall(
    String callId,
  ) {
    return db.collection('calls').doc(callId).snapshots();
  }

  Future<void> answerCall(String callId) async {
    await db.collection('calls').doc(callId).update({
      'status': 'answered',
    });
  }

  Future<void> endCall(String callId) async {
    await db.collection('calls').doc(callId).update({
      'status': 'ended',
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> incomingCalls() {
    final user = auth.currentUser;
    if (user == null) {
      return const Stream.empty();
    }

    return db.collection('calls')
        .where('receiverId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'ringing')
        .snapshots();
  }
}
