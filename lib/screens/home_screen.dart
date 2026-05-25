import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/app_state.dart';
import '../services/book_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state.dart';
import '../widgets/book_shelf.dart';
import '../widgets/category_tabs.dart';
import '../widgets/search_field.dart';
import 'book_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final books = context.read<BookService>();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'InkLeaf',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Fresh reads, synced everywhere',
                            style: TextStyle(color: AppTheme.muted),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppTheme.raised,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_rounded),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SearchField(onChanged: state.setSearchText),
            ),
            SliverToBoxAdapter(
              child: StreamBuilder<List<String>>(
                stream: books.watchCategories(),
                builder: (context, snapshot) {
                  final categories = snapshot.data ?? const ['All'];
                  return CategoryTabs(
                    categories: categories,
                    selected: categories.contains(state.selectedCategory)
                        ? state.selectedCategory
                        : 'All',
                    onSelected: state.selectCategory,
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverFillRemaining(
              hasScrollBody: false,
              child: StreamBuilder<List<Book>>(
                stream: books.watchBooks(
                  category: state.selectedCategory,
                  searchText: state.searchText,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return ErrorState(message: '${snapshot.error}');
                  }
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final list = snapshot.data ?? const <Book>[];
                  if (list.isEmpty) {
                    return EmptyState(
                      title: state.searchText.isEmpty
                          ? 'No books yet'
                          : 'No exact match',
                      message: state.searchText.isEmpty
                          ? 'Add documents to the books collection to fill the shelves.'
                          : 'Try the full title exactly as it is stored in Firestore.',
                    );
                  }

                  final shelves = _groupShelves(list, state.searchText);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final shelf in shelves) ...[
                        BookShelf(
                          title: shelf.title,
                          books: shelf.books,
                          onBookTap: (book) => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BookDetailScreen(book: book),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_ShelfData> _groupShelves(List<Book> books, String searchText) {
    if (searchText.isNotEmpty) {
      return [_ShelfData('Search result', books)];
    }

    final featured = books.take(10).toList();
    final free = books.where((book) => book.isFree).toList();
    final byCategory = <String, List<Book>>{};
    for (final book in books) {
      byCategory.putIfAbsent(book.category, () => []).add(book);
    }

    return [
      _ShelfData('Recommended', featured),
      if (free.isNotEmpty) _ShelfData('Free to read', free),
      ...byCategory.entries.map((entry) => _ShelfData(entry.key, entry.value)),
    ];
  }
}

class _ShelfData {
  const _ShelfData(this.title, this.books);

  final String title;
  final List<Book> books;
}
