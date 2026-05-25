import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_comment.dart';

class CommentService {
  CommentService(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _comments =>
      _db.collection('comments');

  Stream<List<BookComment>> watchComments(String bookId) {
    return _comments
        .where('bookId', isEqualTo: bookId)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          final list = snapshot.docs.map(BookComment.fromSnapshot).toList();
          list.sort((a, b) {
            final left =
                a.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
            final right =
                b.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
            return right.compareTo(left);
          });
          return list;
        });
  }

  Future<void> addComment({
    required String bookId,
    required String userId,
    required String username,
    required String commentText,
  }) async {
    final doc = _comments.doc();
    await doc.set({
      'id': doc.id,
      'bookId': bookId,
      'userId': userId,
      'username': username,
      'commentText': commentText.trim(),
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
