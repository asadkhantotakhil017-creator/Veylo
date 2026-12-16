import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> reportUser({
    required String reportedUserId,
    required String reason,
  }) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Login required');

    await db.collection('reports').add({
      'reporterId': user.uid,
      'reportedUserId': reportedUserId,
      'reason': reason,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }
}
