import 'package:cloud_firestore/cloud_firestore.dart';

class BookComment {
  final String id;
  final String bookId;
  final String userId;
  final String username;
  final String commentText;
  final DateTime? timestamp;

  const BookComment({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.username,
    required this.commentText,
    required this.timestamp,
  });

  factory BookComment.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? {};
    return BookComment(
      id: data['id'] as String? ?? snapshot.id,
      bookId: data['bookId'] as String? ?? '',
      userId: data['userId'] as String? ?? '',
      username: data['username'] as String? ?? 'Reader',
      commentText: data['commentText'] as String? ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
    );
  }
}
