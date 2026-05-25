import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/app_theme.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.width = 128,
    this.height = 184,
    this.hero = false,
  });

  final Book book;
  final double width;
  final double height;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final cover = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.42),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: book.imageUrl.isEmpty
          ? _PlaceholderCover(book: book)
          : Image.network(
              book.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _PlaceholderCover(book: book),
            ),
    );

    if (!hero) return cover;
    return Hero(tag: 'book-cover-${book.id}', child: cover);
  }
}

class _PlaceholderCover extends StatelessWidget {
  const _PlaceholderCover({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final colors = _paletteFor(book.id);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: 18,
            child: Icon(
              Icons.menu_book_rounded,
              size: 96,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.category.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  book.title,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    height: 1.04,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  book.author,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.text, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _paletteFor(String seed) {
    final options = [
      [const Color(0xFF174A7C), const Color(0xFFCB6D51)],
      [const Color(0xFF432371), const Color(0xFFF2A65A)],
      [const Color(0xFF0B6E69), const Color(0xFF1B263B)],
      [const Color(0xFF6B2737), const Color(0xFFE08E45)],
      [const Color(0xFF243B55), const Color(0xFF56B4D3)],
    ];
    return options[seed.hashCode.abs() % options.length];
  }
}
