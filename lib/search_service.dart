
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchService {
  final db = FirebaseFirestore.instance;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> searchUsers(
    String query,
  ) async {
    if (query.trim().isEmpty) return [];

    final result = await db.collection('users')
        .orderBy('name')
        .startAt([query.trim()])
        .endAt(['${query.trim()}\uf8ff'])
        .limit(20)
        .get();

    return result.docs;
  }
}
