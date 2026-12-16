
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GroupService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<String> createGroup({
    required String groupName,
    required List<String> members,
  }) async {
    final uid = auth.currentUser!.uid;

    if (!members.contains(uid)) {
      members.add(uid);
    }

    final group = await db.collection('groups').add({
      'name': groupName.trim(),
      'members': members.toSet().toList(),
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return group.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> myGroups() {
    final uid = auth.currentUser!.uid;

    return db.collection('groups')
        .where('members', arrayContains: uid)
        .snapshots();
  }

  Future<void> sendGroupMessage(
    String groupId,
    String text,
  ) async {
    final uid = auth.currentUser!.uid;
    if (text.trim().isEmpty) return;

    await db.collection('groups')
        .doc(groupId)
        .collection('messages')
        .add({
      'senderId': uid,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> groupMessages(
    String groupId,
  ) {
    return db.collection('groups')
        .doc(groupId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots();
  }
}
