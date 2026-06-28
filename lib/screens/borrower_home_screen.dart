import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/book.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/premium_book_cover.dart';
import 'borrower_book_detail_screen.dart';

class BorrowerHomeScreen extends StatefulWidget {
  final Borrower borrower;
  final ValueChanged<int>? onNavigateToTab;

  const BorrowerHomeScreen({
    super.key,
    required this.borrower,
    this.onNavigateToTab,
  });

  @override
  State<BorrowerHomeScreen> createState() => _BorrowerHomeScreenState();
}

class _BorrowerHomeScreenState extends State<BorrowerHomeScreen> {
  final _db = DatabaseHelper.instance;
  int _activeLoans = 0;
  int _returnedCount = 0;
  int _availableBooks = 0;
  List<Book> _trendingBooks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final stats = await _db.getBorrowerStats(widget.borrower.id!);
    final available = await _db.getAvailableBookCount();
    final trending = await _db.getTrendingBooks(limit: 6);

    if (mounted) {
      setState(() {
        _activeLoans = stats['active']!;
        _returnedCount = stats['returned']!;
        _availableBooks = available;
        _trendingBooks = trending;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        _buildHeader(theme),
                        const SizedBox(height: 24),
                        _buildStatsRow(theme),
                        const SizedBox(height: 28),
                        Text(
                          'Rekomendasi',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Buku yang mungkin kamu suka',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _trendingBooks.isNotEmpty
                            ? _buildTrendingRow()
                            : _buildEmptyRecommendation(),
                        const SizedBox(height: 28),
                        Text(
                          'Menu Cepat',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildQuickMenu(),
                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.secondary.withAlpha(30),
          child: Text(
            widget.borrower.name.isNotEmpty
                ? widget.borrower.name[0].toUpperCase()
                : '?',
            style: TextStyle(
              color: AppColors.secondary,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, ${widget.borrower.name.split(' ').first}!',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Selamat datang di perpustakaan',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            AppColors.secondary.withAlpha(80),
            AppColors.secondaryDark.withAlpha(60),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.secondary.withAlpha(60),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  '$_activeLoans',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Dipinjam',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withAlpha(180),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppColors.glassBorder,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  '$_returnedCount',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
                Text(
                  'Dikembalikan',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.success.withAlpha(200),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppColors.glassBorder,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  '$_availableBooks',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Tersedia',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withAlpha(180),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingRow() {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _trendingBooks.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final book = _trendingBooks[i];
          return _TrendingCard(
            book: book,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BorrowerBookDetailScreen(
                    book: book,
                    borrower: widget.borrower,
                  ),
                ),
              );
            },
            onBorrow: () => _requestBorrow(book),
          );
        },
      ),
    );
  }

  Widget _buildEmptyRecommendation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColors.surfaceLight.withAlpha(60),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          Icon(Icons.auto_stories_rounded,
              size: 40, color: AppColors.textMuted.withAlpha(80)),
          const SizedBox(height: 8),
          Text(
            'Belum ada rekomendasi',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickMenu() {
    return Row(
      children: [
        Expanded(
          child: _QuickMenuCard(
            icon: Icons.book_rounded,
            label: 'Buku\nSaya',
            color: AppColors.secondary,
            onTap: () => widget.onNavigateToTab?.call(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickMenuCard(
            icon: Icons.search_rounded,
            label: 'Cari\nBuku',
            color: AppColors.primary,
            onTap: _showBorrowBookSheet,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: _QuickMenuCard(
            icon: Icons.person_rounded,
            label: 'Profil\nSaya',
            color: AppColors.warning,
            onTap: () => widget.onNavigateToTab?.call(3),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickMenuCard(
            icon: Icons.history_rounded,
            label: 'Riwayat',
            color: AppColors.tertiary,
            onTap: () => widget.onNavigateToTab?.call(2),
          ),
        ),
      ],
    );
  }

  Future<void> _showBorrowBookSheet() async {
    final books = await _db.getBooks();
    final allLoans = await _db.getLoansWithDetails();
    final unavailableIds = allLoans
        .where((l) =>
            l['status'] == 'Dipinjam' || l['status'] == 'Menunggu Konfirmasi')
        .map((l) => l['bookId'] as int)
        .toSet();

    if (!mounted) return;

    final searchCtrl = TextEditingController();
    final filtered = ValueNotifier<List<Book>>(books);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.85,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (_, scrollCtrl) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    gradient: LinearGradient(
                      colors: [AppColors.surface, AppColors.surfaceLight],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 40, height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: AppColors.textMuted.withAlpha(80),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            const Text('Cari Buku',
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                            const Spacer(),
                            Text('${filtered.value.length} tersedia',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          controller: searchCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Cari judul atau penulis...',
                            hintStyle: TextStyle(color: AppColors.textMuted),
                            prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary),
                            suffixIcon: searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded, color: Colors.white54),
                                    onPressed: () {
                                      searchCtrl.clear();
                                      setSheetState(() => filtered.value = books);
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: AppColors.surfaceLight.withAlpha(120),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (q) {
                            final f = q.isEmpty
                                ? books
                                : books
                                    .where((b) =>
                                        b.title.toLowerCase().contains(q.toLowerCase()) ||
                                        b.author.toLowerCase().contains(q.toLowerCase()))
                                    .toList();
                            setSheetState(() => filtered.value = f);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: filtered.value.isEmpty
                            ? Center(
                                child: Text('Buku tidak ditemukan',
                                    style: TextStyle(color: AppColors.textMuted)))
                            : ListView.builder(
                                controller: scrollCtrl,
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                itemCount: filtered.value.length,
                                itemBuilder: (_, i) {
                                  final book = filtered.value[i];
                                  final isUnavailable = unavailableIds.contains(book.id);
                                  return _buildBookPickerItem(book, isUnavailable, ctx);
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
    searchCtrl.dispose();
  }

  Future<void> _requestBorrow(Book book) async {
    if (!widget.borrower.disetujui) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Akun Anda belum disetujui admin. Silakan hubungi admin.')),
            ],
          ),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
      return;
    }
    final existing = await _db.getLoansWithDetailsByBorrower(widget.borrower.id!);
    final alreadyRequested = existing.any((l) =>
        l['bookId'] == book.id &&
        (l['status'] == 'Dipinjam' || l['status'] == 'Menunggu Konfirmasi'));

    if (alreadyRequested) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Buku ini sudah dipinjam atau menunggu konfirmasi')),
            ],
          ),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
      return;
    }

    await _db.requestLoan(book.id!, widget.borrower.id!);
    _loadData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text('Permintaan peminjaman dikirim, menunggu konfirmasi admin')),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _buildBookPickerItem(Book book, bool isUnavailable, BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BorrowerBookDetailScreen(
                book: book,
                borrower: widget.borrower,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppColors.surfaceLight.withAlpha(90),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44, height: 60,
                  child: PremiumBookCover(
                    book: book,
                    heroTag: 'picker_cover_${book.id}',
                    borderRadius: 0,
                    showSpineShadow: false,
                    width: 44,
                    height: 60,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(book.author,
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('${book.pageCount} hlm · ${book.category}',
                        style: TextStyle(color: AppColors.textMuted.withAlpha(150), fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isUnavailable)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.error.withAlpha(20),
                  ),
                  child: Text('Tidak Tersedia',
                      style: TextStyle(color: AppColors.error, fontSize: 11, fontWeight: FontWeight.w600)),
                )
              else
                SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _requestBorrow(book);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text('Pinjam', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendingCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  final VoidCallback onBorrow;

  const _TrendingCard({
    required this.book,
    required this.onTap,
    required this.onBorrow,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: PremiumBookCover(
                book: book,
                heroTag: 'trending_cover_${book.id}',
                borderRadius: 0,
                showSpineShadow: true,
                width: 150,
                height: 140,
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              decoration: BoxDecoration(
                color: AppColors.glassBg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withAlpha(220),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          book.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withAlpha(120),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: onBorrow,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondary,
                            AppColors.secondary.withAlpha(200),
                          ],
                        ),
                      ),
                      child: const Text(
                        'Pinjam',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickMenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickMenuCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: color.withAlpha(25),
          border: Border.all(color: color.withAlpha(50)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withAlpha(200),
                    height: 1.3,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
