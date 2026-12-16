
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PrivacyService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> updatePrivacy({
    bool? showOnline,
    bool? showLastSeen,
    bool? allowMessages,
  }) async {
    final uid = auth.currentUser!.uid;

    final data = <String, dynamic>{};

    if (showOnline != null) {
      data['showOnline'] = showOnline;
    }

    if (showLastSeen != null) {
      data['showLastSeen'] = showLastSeen;
    }

    if (allowMessages != null) {
      data['allowMessages'] = allowMessages;
    }

    await db.collection('users').doc(uid).set(
      data,
      SetOptions(merge: true),
    );
  }

  Future<Map<String, dynamic>?> getPrivacy() async {
    final uid = auth.currentUser!.uid;

    final doc = await db.collection('users').doc(uid).get();
    return doc.data();
  }
}
