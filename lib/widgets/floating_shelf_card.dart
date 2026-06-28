import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/book.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../theme/app_curves.dart';
import '../screens/book_detail_screen.dart';
import '../screens/book_form_screen.dart';
import 'glass_container.dart';
import 'glow_progress_bar.dart';
import 'premium_badge.dart';
import 'telemetry_stats.dart';
import 'hover_widget.dart';
import 'premium_book_cover.dart';

/// Glassmorphic list card for the secondary "Floating Shelf" collection.
///
/// Features:
/// - BackdropFilter blur background
/// - 1px metallic border with subtle gradient
/// - Razor‑thin [GlowProgressBar] for reading progress
/// - [TelemetryStat] dashboard for metadata
/// - Optional [PremiumBadge]
/// - Hero‑compatible cover thumbnail via [PremiumBookCover]
class FloatingShelfCard extends StatelessWidget {
  final Book book;
  final VoidCallback onRefresh;
  final int index;
  final double staggerValue;

  const FloatingShelfCard({
    super.key,
    required this.book,
    required this.onRefresh,
    required this.index,
    required this.staggerValue,
  });

  bool get _isPremium => book.rating >= 4.5;

  double get _readingProgress => switch (book.status) {
        'Sudah Dibaca' => 1.0,
        'Sedang Dibaca' => 0.55,
        _ => 0.15,
      };

  Color get _progressColor => switch (book.status) {
        'Sudah Dibaca' => AppColors.success,
        'Sedang Dibaca' => AppColors.cyan,
        _ => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final delay = index * 0.04;
    final fade = (staggerValue - delay).clamp(0.0, 1.0);
    final ty = 20 * (1 - fade);

    return Opacity(
      opacity: fade,
      child: Transform.translate(
        offset: Offset(0, ty),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          child: HoverWidget(
            scaleEnd: 1.01,
            glowOpacity: 0.08,
            glowColor: _isPremium ? AppColors.teal : cs.tertiary,
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, _, _) =>
                    BookDetailScreen(book: book, onRefresh: onRefresh),
                transitionsBuilder: (_, anim, _, child) {
                  final curve = CurvedAnimation(
                      parent: anim, curve: AppCurves.premiumSpring);
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.06, 0),
                      end: Offset.zero,
                    ).animate(curve),
                    child: FadeTransition(
                      opacity:
                          Tween<double>(begin: 0.0, end: 1.0).animate(curve),
                      child: child,
                    ),
                  );
                },
                transitionDuration: AppCurves.durationSlow,
              ),
            ),
            child: GlassContainer(
              padding: const EdgeInsets.all(0),
              borderRadius: AppSizes.radiusMd,
              blurIntensity: 10,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    SizedBox(
                      width: 90,
                      child: PremiumBookCover(
                        book: book,
                        heroTag: 'book_cover_${book.id}',
                        borderRadius: AppSizes.radiusMd,
                        showSpineShadow: false,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    book.title.toUpperCase(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                      letterSpacing: 1.2,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                                if (_isPremium) ...[
                                  const SizedBox(width: 6),
                                  const PremiumBadge(label: 'PREMIUM'),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),

                            TelemetryRow(
                              stats: [
                                TelemetryStat(
                                  icon: Icons.person_outline_rounded,
                                  value: book.author,
                                  color: AppColors.textMuted,
                                  showDivider: false,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),

                            TelemetryRow(
                              stats: [
                                TelemetryStat(
                                  icon: Icons.menu_book_rounded,
                                  value: '${book.pageCount} hlm',
                                ),
                                TelemetryStat(
                                  icon: Icons.star_rounded,
                                  value: book.rating.toStringAsFixed(1),
                                  color: AppColors.teal,
                                ),
                                TelemetryStat(
                                  icon: Icons.category_rounded,
                                  value: book.category,
                                ),
                              ],
                            ),

                            const Spacer(),

                            GlowProgressBar(
                              progress: _readingProgress,
                              glowColor: _progressColor,
                              height: 1.5,
                              glowRadius: 5,
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _progressColor,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  book.status,
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: _progressColor,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Admin inline actions
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    BookFormScreen(book: book),
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: cs.secondary.withAlpha(20),
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusSm),
                                border: Border.all(
                                  color: cs.secondary.withAlpha(40),
                                ),
                              ),
                              child: Icon(
                                Icons.edit_rounded,
                                size: 12,
                                color: cs.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => _confirmDelete(context, book),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.error.withAlpha(20),
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusSm),
                                border: Border.all(
                                  color: AppColors.error.withAlpha(40),
                                ),
                              ),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 12,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Book bk) {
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
          'Apakah kamu yakin ingin menghapus "${bk.title}"?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal',
                style: TextStyle(color: Theme.of(context).colorScheme.primary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await DatabaseHelper.instance.deleteBook(bk.id!);
              if (context.mounted) onRefresh();
            },
            child: const Text('Hapus',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
