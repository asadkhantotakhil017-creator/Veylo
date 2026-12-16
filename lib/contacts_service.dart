
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ContactsService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> getContacts() {
    final uid = auth.currentUser!.uid;

    return db.collection('contacts')
        .where('ownerId', isEqualTo: uid)
        .snapshots();
  }

  Future<void> addContact({
    required String contactId,
    required String contactName,
  }) async {
    final uid = auth.currentUser!.uid;

    if (uid == contactId) return;

    await db.collection('contacts').doc('${uid}_$contactId').set({
      'ownerId': uid,
      'contactId': contactId,
      'contactName': contactName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeContact(String contactId) async {
    final uid = auth.currentUser!.uid;

    await db.collection('contacts')
        .doc('${uid}_$contactId')
        .delete();
  }
}
