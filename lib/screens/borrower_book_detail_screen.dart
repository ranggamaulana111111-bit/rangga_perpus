import 'dart:io' show File;
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/book.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/premium_chip.dart';
import '../widgets/glass_container.dart';
import '../widgets/hover_widget.dart';
import '../widgets/holographic_sheen.dart';
import 'book_reader_screen.dart';

class BorrowerBookDetailScreen extends StatefulWidget {
  final Book book;
  final Borrower borrower;

  const BorrowerBookDetailScreen({
    super.key,
    required this.book,
    required this.borrower,
  });

  @override
  State<BorrowerBookDetailScreen> createState() =>
      _BorrowerBookDetailScreenState();
}

class _BorrowerBookDetailScreenState extends State<BorrowerBookDetailScreen> {
  final _db = DatabaseHelper.instance;
  bool _isFavorite = false;
  bool _isAvailable = true;
  bool _borrowing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final fav = await _db.isFavorite(widget.book.id!);
    final active = await _db.getActiveLoanByBook(widget.book.id!);
    if (mounted) {
      setState(() {
        _isFavorite = fav;
        _isAvailable = active == null;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    await _db.toggleFavorite(widget.book.id!);
    if (mounted) setState(() => _isFavorite = !_isFavorite);
  }

  Future<void> _requestBorrow() async {
    if (!widget.borrower.disetujui) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Expanded(child: Text('Akun Anda belum disetujui admin. Silakan hubungi admin.')),
            ],
          ),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      );
      return;
    }
    setState(() => _borrowing = true);
    try {
      await _db.requestLoan(widget.book.id!, widget.borrower.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Text('Permintaan dipinjam dikirim. Menunggu konfirmasi admin.'),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _borrowing = false);
    }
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
            expandedHeight: 480,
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
                padding: const EdgeInsets.only(right: 12, top: 4),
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
                      transitionBuilder: (w, a) =>
                          ScaleTransition(scale: a, child: w),
                      child: Icon(
                        _isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: _isFavorite ? AppColors.error : Colors.white,
                        size: 18,
                        key: ValueKey(_isFavorite),
                      ),
                    ),
                  ),
                  onPressed: _toggleFavorite,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                book.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              titlePadding:
                  const EdgeInsetsDirectional.only(start: 72, bottom: 16),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'borrower_cover_${book.id}',
                    child: book.rating >= 4.5
                        ? HolographicSheen(
                            sheenColor: AppColors.teal,
                            opacity: 0.2,
                            child: book.coverImageUrl != null
                                ? _coverImage(book)
                                : _gradientBg(book),
                          )
                        : book.coverImageUrl != null
                            ? _coverImage(book)
                            : _gradientBg(book),
                  ),
                  // Spine shadow effect
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 24,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black.withAlpha(120),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Gradient fade at bottom — shifted lower to show more cover
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.bgDark.withAlpha(240),
                            ],
                            stops: const [0.3, 1.0],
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
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: TextStyle(
                      fontSize: 26,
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
                  const SizedBox(height: 16),

                  // Availability + quick info row
                  Row(
                    children: [
                      _availabilityChip(cs),
                      const SizedBox(width: 10),
                      PremiumChip(
                        label: book.category,
                        icon: Icons.category_rounded,
                        style: PremiumChipStyle.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Stats row
                  _statsRow(cs),
                  const SizedBox(height: 28),

                  // Synopsis
                  Text(
                    'SINOPSIS',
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
                          : 'Tidak ada sinopsis.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.7,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── PRIMARY CTA: PINJAM BUKU ──
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: HoverWidget(
                      scaleEnd: 1.02,
                      glowOpacity: 0.25,
                      glowColor: AppColors.cyan,
                      onTap: _isAvailable && !_borrowing && widget.borrower.disetujui ? _requestBorrow : null,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                          gradient: LinearGradient(
                            colors: [
                              AppColors.cyan,
                              AppColors.cyan.withAlpha(200),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.cyan.withAlpha(80),
                              blurRadius: 24,
                              offset: const Offset(0, 6),
                            ),
                            BoxShadow(
                              color: AppColors.cyan.withAlpha(40),
                              blurRadius: 48,
                              spreadRadius: -4,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _borrowing
                                  ? Icons.hourglass_top_rounded
                                  : Icons.download_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _borrowing
                                  ? 'MENGIRIM...'
                                  : 'PINJAM BUKU',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── SECONDARY CTA: BACA SEKARANG ──
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: HoverWidget(
                      scaleEnd: 1.02,
                      glowOpacity: 0.12,
                      glowColor: cs.secondary,
                      onTap: widget.borrower.disetujui
                      ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BookReaderScreen(book: widget.book),
                            ),
                          )
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Row(
                                children: [
                                  Icon(Icons.info_outline_rounded,
                                      color: Colors.white, size: 18),
                                  SizedBox(width: 10),
                                  Expanded(
                                      child: Text(
                                          'Akun Anda belum disetujui admin. Silakan hubungi admin.')),
                                ],
                              ),
                              backgroundColor: AppColors.warning,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                          );
                        },
                      child: Container(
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
                            color: cs.secondary.withAlpha(60),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_stories_rounded,
                                color: cs.secondary, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'BACA SEKARANG',
                              style: TextStyle(
                                color: cs.secondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _availabilityChip(ColorScheme cs) {
    final color = _isAvailable ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withAlpha(20),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withAlpha(100),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _isAvailable ? 'Tersedia' : 'Dipinjam',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsRow(ColorScheme cs) {
    final book = widget.book;
    return Row(
      children: [
        _miniStat(Icons.calendar_today_rounded, '${book.year}', cs),
        _miniStat(Icons.menu_book_rounded, '${book.pageCount} hlm', cs),
        _miniStat(Icons.star_rounded, book.rating.toStringAsFixed(1), cs),
      ],
    );
  }

  Widget _miniStat(IconData icon, String label, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.glassBorder,
                border: Border.all(color: AppColors.glassHighlight),
              ),
              child: Text(
                book.title.split(' ').take(3).map((w) => w[0]).join(),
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
              padding: const EdgeInsets.symmetric(horizontal: 48),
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
}
