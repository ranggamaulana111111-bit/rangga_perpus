import 'dart:async';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/book.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/glass_container.dart';
import '../widgets/hover_widget.dart';
import '../widgets/premium_book_cover.dart';
import '../widgets/section_header.dart';
import '../widgets/borrower_book_card.dart';
import 'borrower_book_detail_screen.dart';

class BorrowerBookListScreen extends StatefulWidget {
  final Borrower borrower;

  const BorrowerBookListScreen({super.key, required this.borrower});

  @override
  State<BorrowerBookListScreen> createState() => _BorrowerBookListScreenState();
}

class _BorrowerBookListScreenState extends State<BorrowerBookListScreen> {
  final _db = DatabaseHelper.instance;
  List<Book> _books = [];
  List<Book> _trending = [];
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadBooks({String? query}) async {
    setState(() => _loading = true);
    try {
      final books = query != null && query.isNotEmpty
          ? await _db.searchBooks(query)
          : await _db.getBooks();
      final trending = await _db.getTrendingBooks(limit: 5);
      if (mounted) {
        setState(() {
          _books = books;
          _trending = trending;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _loadBooks(query: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return CustomScrollView(
      slivers: [
        // ── Asymmetrical Header ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KOLEKSI',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: 3,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jelajahi perpustakaan digital',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: cs.secondary.withAlpha(18),
                    border: Border.all(
                      color: cs.secondary.withAlpha(40),
                    ),
                  ),
                  child: Icon(
                    Icons.auto_stories_rounded,
                    color: cs.secondary,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Glass Search Bar ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GlassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              borderRadius: AppSizes.radiusMd,
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearchChanged,
                style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Cari judul atau penulis...',
                  hintStyle: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    letterSpacing: 0.3,
                  ),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: AppColors.textMuted, size: 20),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear_rounded,
                              color: AppColors.textMuted, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            _loadBooks();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),

        // ── Trending carousel ──
        if (_trending.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 12),
              child: SectionHeader(
                title: 'TRENDING',
                subtitle: '${_trending.length} judul populer',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 250,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _trending.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, i) {
                  final book = _trending[i];
                  return SizedBox(
                    width: 150,
                    child: HoverWidget(
                      scaleEnd: 1.04,
                      glowOpacity: 0.12,
                      glowColor: book.rating >= 4.5
                          ? AppColors.teal
                          : cs.tertiary,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                    builder: (_) => BorrowerBookDetailScreen(
                              book: book,
                              borrower: widget.borrower,
                            ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PremiumBookCover(
                            book: book,
                            heroTag: 'borrower_cover_${book.id}',
                            borderRadius: 10,
                            showSpineShadow: true,
                            width: 150,
                            height: 180,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: 0.3,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],

        // ── Book grid header ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Row(
              children: [
                Text(
                  'KOLEKSI BUKU',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.5,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: AppColors.glassBg,
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Text(
                    '${_books.length}',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Book grid (2 columns) ──
        if (_loading)
          const SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (_books.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(60),
              child: Column(
                children: [
                  Icon(Icons.menu_book_rounded,
                      size: 48, color: AppColors.textMuted.withAlpha(80)),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada buku ditemukan',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 24,
                crossAxisSpacing: 16,
                childAspectRatio: 0.66,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final book = _books[i];
                  return BorrowerBookCard(
                    book: book,
                    borrowerId: widget.borrower.id!,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BorrowerBookDetailScreen(
                              book: book,
                              borrower: widget.borrower,
                            ),
                      ),
                    ),
                  );
                },
                childCount: _books.length,
              ),
            ),
          ),

        // Bottom padding
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}
