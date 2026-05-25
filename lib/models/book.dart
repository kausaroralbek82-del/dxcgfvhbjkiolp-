import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final String imageUrl;
  final String category;
  final DateTime? createdAt;
  final bool isFree;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.createdAt,
    required this.isFree,
  });

  factory Book.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? {};
    return Book(
      id: data['id'] as String? ?? snapshot.id,
      title: data['title'] as String? ?? 'Untitled Book',
      author: data['author'] as String? ?? 'Unknown author',
      description: data['description'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      category: data['category'] as String? ?? 'Featured',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      isFree: data['isFree'] as bool? ?? false,
    );
  }
}
