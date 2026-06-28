import 'dart:io' show File;
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/premium_chip.dart';
import '../widgets/glass_container.dart';
import '../widgets/hover_widget.dart';
import 'book_form_screen.dart';
import 'book_loan_screen.dart';
import 'book_reader_screen.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;
  final VoidCallback onRefresh;

  const BookDetailScreen({
    super.key,
    required this.book,
    required this.onRefresh,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _pendingLoans = [];
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadPending();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    final fav = await _db.isFavorite(widget.book.id!);
    if (mounted) setState(() => _isFavorite = fav);
  }

  Future<void> _toggleFavorite() async {
    await _db.toggleFavorite(widget.book.id!);
    if (mounted) setState(() => _isFavorite = !_isFavorite);
    widget.onRefresh();
  }

  Future<void> _loadPending() async {
    final loans =
        await _db.getLoansWithDetailsByBook(widget.book.id!);
    final pending =
        loans.where((l) => l['status'] == 'Menunggu Konfirmasi').toList();
    if (mounted) setState(() => _pendingLoans = pending);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final book = widget.book;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            backgroundColor: AppColors.bgDark,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.bgDark.withAlpha(200),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4, top: 4),
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.bgDark.withAlpha(200),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (w, a) => ScaleTransition(scale: a, child: w),
                      child: Icon(
                        _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: _isFavorite ? AppColors.error : Colors.white,
                        size: 18,
                        key: ValueKey(_isFavorite),
                      ),
                    ),
                  ),
                  onPressed: _toggleFavorite,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 4),
                child: PopupMenuButton<String>(
                  icon: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.bgDark.withAlpha(200),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: const Icon(
                      Icons.more_vert_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: AppColors.glassBorder),
                  ),
                  onSelected: (v) async {
                    if (v == 'edit') {
                      final result = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              BookFormScreen(book: widget.book),
                        ),
                      );
                      if (result == true && context.mounted) {
                        widget.onRefresh();
                        Navigator.pop(context);
                      }
                    } else if (v == 'delete') {
                      _deleteBook(context);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit_rounded,
                            color: Colors.white, size: 18),
                        title: Text('Edit',
                            style: TextStyle(color: Colors.white)),
                        dense: true,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete_rounded,
                            color: AppColors.error, size: 18),
                        title: Text('Hapus',
                            style: TextStyle(color: AppColors.error)),
                        dense: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                book.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              titlePadding: const EdgeInsetsDirectional.only(
                  start: 72, bottom: 16),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'book_cover_${book.id}',
                    child: book.coverImageUrl != null
                        ? _coverImage(book)
                        : _gradientBg(book),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.bgDark.withAlpha(220),
                            ],
                            stops: const [0.55, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.5,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book.author,
                    style: TextStyle(
                      color: cs.secondary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      PremiumChip(
                        label: book.category,
                        icon: Icons.category_rounded,
                        style: PremiumChipStyle.neutral,
                      ),
                      PremiumChip(
                        label: book.status,
                        icon: AppColors.statusIcon(book.status),
                        style: statusToChipStyle(book.status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      PremiumChip(
                        label: '${book.pageCount} hlm',
                        icon: Icons.menu_book_rounded,
                        style: PremiumChipStyle.neutral,
                      ),
                      PremiumChip(
                        label: book.rating.toStringAsFixed(1),
                        icon: Icons.star_rounded,
                        style: PremiumChipStyle.neutral,
                      ),
                      PremiumChip(
                        label: '${book.year}',
                        icon: Icons.calendar_today_rounded,
                        style: PremiumChipStyle.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'DESKRIPSI',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassContainer(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      book.description.isNotEmpty
                          ? book.description
                          : 'Tidak ada deskripsi.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.7,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  GlassContainer(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatItem(
                          icon: Icons.calendar_today_rounded,
                          label: 'Tahun',
                          value: '${book.year}',
                        ),
                        _StatItem(
                          icon: Icons.menu_book_rounded,
                          label: 'Halaman',
                          value: '${book.pageCount}',
                        ),
                        _StatItem(
                          icon: Icons.star_rounded,
                          label: 'Rating',
                          value: book.rating.toStringAsFixed(1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: HoverWidget(
                      scaleEnd: 1.02,
                      glowOpacity: 0.15,
                      glowColor: cs.secondary,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              BookReaderScreen(book: widget.book),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                          gradient: LinearGradient(
                            colors: [
                              cs.secondary,
                              cs.secondary.withAlpha(200),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: cs.secondary.withAlpha(60),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_stories_rounded,
                                color: cs.onSecondary, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'BACA BUKU',
                              style: TextStyle(
                                color: cs.onSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_pendingLoans.isNotEmpty)
                    _buildPendingSection(cs),

                  FutureBuilder<Loan?>(
                    future: DatabaseHelper.instance
                        .getActiveLoanByBook(widget.book.id!),
                    builder: (_, snap) {
                      final active = snap.data;
                      return GlassContainer(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: (active != null
                                        ? AppColors.warning
                                        : AppColors.success)
                                    .withAlpha(20),
                              ),
                              child: Icon(
                                active != null
                                    ? Icons.hourglass_top_rounded
                                    : Icons.check_circle_outline_rounded,
                                color: active != null
                                    ? AppColors.warning
                                    : AppColors.success,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    active != null
                                        ? 'Sedang Dipinjam'
                                        : 'Tersedia',
                                    style: TextStyle(
                                      color: active != null
                                          ? AppColors.warning
                                          : AppColors.success,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  if (active != null)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(top: 2),
                                      child: Text(
                                        'Jatuh tempo: ${active.dueDate.substring(0, 10)}',
                                        style: TextStyle(
                                          color: AppColors.warning
                                              .withAlpha(180),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookLoanScreen(
                                      book: widget.book),
                                ),
                              ).then((_) {
                                widget.onRefresh();
                                _loadPending();
                              }),
                              style: TextButton.styleFrom(
                                foregroundColor: cs.secondary,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12),
                              ),
                              child: const Text(
                                'Kelola',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // ── CRUD Actions ──
                  Row(
                    children: [
                      Expanded(
                        child: HoverWidget(
                          scaleEnd: 1.02,
                          glowOpacity: 0.1,
                          glowColor: cs.secondary,
                          onTap: () async {
                            final result = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    BookFormScreen(book: widget.book),
                              ),
                            );
                            if (result == true && context.mounted) {
                              widget.onRefresh();
                              Navigator.pop(context);
                            }
                          },
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusMd),
                              gradient: LinearGradient(
                                colors: [
                                  cs.secondary.withAlpha(25),
                                  cs.secondary.withAlpha(10),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: cs.secondary.withAlpha(50),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.edit_rounded,
                                    color: cs.secondary, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  'EDIT',
                                  style: TextStyle(
                                    color: cs.secondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HoverWidget(
                          scaleEnd: 1.02,
                          glowOpacity: 0.1,
                          glowColor: AppColors.error,
                          onTap: () => _deleteBook(context),
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusMd),
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.error.withAlpha(25),
                                  AppColors.error.withAlpha(10),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: AppColors.error.withAlpha(50),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.delete_outline_rounded,
                                    color: AppColors.error, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  'HAPUS',
                                  style: TextStyle(
                                    color: AppColors.error,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingSection(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        borderColor: AppColors.warning.withAlpha(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.warning.withAlpha(20),
                  ),
                  child: Icon(Icons.hourglass_empty_rounded,
                      size: 14, color: AppColors.warning),
                ),
                const SizedBox(width: 10),
                Text(
                  'Permintaan Peminjaman',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._pendingLoans.map((pl) {
              final name = pl['borrowerName'] ?? '-';
              final phone = pl['borrowerPhone'] ?? '-';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AppSizes.radiusSm),
                    color: AppColors.glassBg,
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12)),
                            const SizedBox(height: 2),
                            Text(phone,
                                style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11)),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await _db.confirmLoan(pl['id'] as int);
                          _loadPending();
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.success,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Setujui',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                      TextButton(
                        onPressed: () async {
                          final confirm =
                              await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(8),
                                side: const BorderSide(
                                    color: AppColors.glassBorder),
                              ),
                              title: const Text('Tolak'),
                              content: const Text(
                                'Tolak permintaan ini?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(ctx, false),
                                  child: const Text('Batal'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(ctx, true),
                                  child: const Text('Tolak',
                                      style: TextStyle(
                                          color: AppColors.error)),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await _db.rejectLoan(
                                pl['id'] as int);
                            _loadPending();
                          }
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Tolak',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _coverImage(Book book) {
    final url = book.coverImageUrl!;
    if (url.startsWith('http')) {
      return Image.network(
        url,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _gradientBg(book),
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : _gradientBg(book),
      );
    }
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _gradientBg(book),
      );
    }
    return Image.file(
      File(url),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _gradientBg(book),
    );
  }

  Widget _gradientBg(Book book) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [book.coverColor1, book.coverColor2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.glassBorder,
                border: Border.all(color: AppColors.glassHighlight),
              ),
              child: Text(
                book.title
                    .split(' ')
                    .take(3)
                    .map((w) => w[0])
                    .join(),
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withAlpha(230),
                  letterSpacing: 6,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                book.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withAlpha(230),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteBook(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        title: const Text(
          'Hapus Buku',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus "${widget.book.title}"?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal',
                style: TextStyle(color: cs.primary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await DatabaseHelper.instance
                  .deleteBook(widget.book.id!);
              if (context.mounted) {
                widget.onRefresh();
                Navigator.pop(context);
                AppColors.showError(
                    context, 'Buku berhasil dihapus');
              }
            },
            child: const Text('Hapus',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Icon(icon, color: cs.secondary, size: 18),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.textMuted,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
