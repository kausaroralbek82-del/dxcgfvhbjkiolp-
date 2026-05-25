import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book.dart';

class BookService {
  BookService(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _books =>
      _db.collection('books');

  Stream<List<Book>> watchBooks({
    String category = 'All',
    String searchText = '',
  }) {
    final trimmedSearch = searchText.trim();

    if (trimmedSearch.isNotEmpty) {
      return _books
          .where('titleLower', isEqualTo: trimmedSearch.toLowerCase())
          .snapshots(includeMetadataChanges: true)
          .map((snapshot) => snapshot.docs.map(Book.fromSnapshot).toList());
    }

    Query<Map<String, dynamic>> query = _books.orderBy(
      'createdAt',
      descending: true,
    );

    if (category != 'All') {
      query = _books.where('category', isEqualTo: category);
    }

    return query.snapshots(includeMetadataChanges: true).map((snapshot) {
      final list = snapshot.docs.map(Book.fromSnapshot).toList();
      list.sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
      return list;
    });
  }

  Stream<List<String>> watchCategories() {
    return _books.snapshots(includeMetadataChanges: true).map((snapshot) {
      final categories = snapshot.docs
          .map((doc) => (doc.data()['category'] as String?)?.trim())
          .whereType<String>()
          .where((category) => category.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
      return ['All', ...categories];
    });
  }
}
