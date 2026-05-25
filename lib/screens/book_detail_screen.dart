import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/book_comment.dart';
import '../services/auth_service.dart';
import '../services/comment_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state.dart';
import '../widgets/book_cover.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final _controller = TextEditingController();
  bool _posting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final comments = context.read<CommentService>();
    final auth = context.read<AuthService>();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              title: Text(widget.book.title),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: BookCover(
                        book: widget.book,
                        width: 190,
                        height: 282,
                        hero: true,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.book.title,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.book.author,
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _CategoryPill(label: widget.book.category),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.chrome_reader_mode_rounded),
                        label: const Text('Open reader'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.gold,
                          foregroundColor: const Color(0xFF1D1605),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.book.description.isEmpty
                          ? 'No description has been added yet.'
                          : widget.book.description,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Comments',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 14),
                    _CommentComposer(
                      controller: _controller,
                      posting: _posting,
                      onPost: () => _postComment(auth, comments),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            StreamBuilder<List<BookComment>>(
              stream: comments.watchComments(widget.book.id),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return SliverToBoxAdapter(
                    child: ErrorState(message: '${snapshot.error}'),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final list = snapshot.data ?? const <BookComment>[];
                if (list.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: EmptyState(
                      title: 'No comments yet',
                      message: 'Be the first reader to share a thought.',
                      icon: Icons.mode_comment_outlined,
                    ),
                  );
                }

                return SliverList.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      index == 0 ? 0 : 0,
                      20,
                      index == list.length - 1 ? 28 : 0,
                    ),
                    child: _CommentTile(comment: list[index]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _postComment(AuthService auth, CommentService comments) async {
    final text = _controller.text.trim();
    if (text.isEmpty || _posting) return;

    setState(() => _posting = true);
    try {
      await auth.ensureSignedIn();
      final user = auth.currentUser ?? FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await comments.addComment(
        bookId: widget.book.id,
        userId: user.uid,
        username: user.displayName?.trim().isNotEmpty == true
            ? user.displayName!
            : 'Guest Reader',
        commentText: text,
      );
      _controller.clear();
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.raised,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.mint,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CommentComposer extends StatelessWidget {
  const _CommentComposer({
    required this.controller,
    required this.posting,
    required this.onPost,
  });

  final TextEditingController controller;
  final bool posting;
  final VoidCallback onPost;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Write a comment',
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.filled(
          onPressed: posting ? null : onPost,
          icon: posting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_rounded),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.gold,
            foregroundColor: const Color(0xFF1D1605),
            fixedSize: const Size(52, 52),
          ),
        ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});

  final BookComment comment;

  @override
  Widget build(BuildContext context) {
    final time = comment.timestamp == null
        ? 'sending'
        : DateFormat('MMM d, HH:mm').format(comment.timestamp!);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  comment.username,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                time,
                style: const TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment.commentText,
            style: const TextStyle(color: AppTheme.text, height: 1.35),
          ),
        ],
      ),
    );
  }
}
