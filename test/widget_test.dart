import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yandexbooks/models/book.dart';
import 'package:yandexbooks/widgets/book_card.dart';

void main() {
  testWidgets('book card renders catalog content', (tester) async {
    const book = Book(
      id: 'sample',
      title: 'The Quiet Atlas',
      author: 'Mira Stone',
      description: 'A luminous travel journal.',
      imageUrl: '',
      category: 'Fiction',
      createdAt: null,
      isFree: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(body: BookCard(book: book, onTap: () {})),
      ),
    );

    expect(find.text(book.title), findsWidgets);
    expect(find.text(book.category), findsOneWidget);
    expect(find.text('FREE'), findsOneWidget);
  });
}
