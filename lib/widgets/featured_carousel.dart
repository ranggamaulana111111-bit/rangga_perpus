import 'package:flutter/material.dart';
import '../models/book.dart';
import '../theme/app_colors.dart';
import '../theme/app_curves.dart';
import '../theme/app_sizes.dart';
import '../screens/book_detail_screen.dart';
import 'premium_book_cover.dart';
import 'premium_badge.dart';
import 'telemetry_stats.dart';

/// Horizontal parallax carousel that presents the first N books as
/// a luxury "featured collection" with 3D tilt, holographic sheen,
/// studio‑lighting overlay, and dynamic shadows.
class FeaturedCarousel extends StatefulWidget {
  final List<Book> books;
  final VoidCallback onRefresh;

  const FeaturedCarousel({
    super.key,
    required this.books,
    required this.onRefresh,
  });

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  late PageController _pageCtrl;
  double _pageOffset = 0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController(viewportFraction: 0.8);
    _pageCtrl.addListener(() {
      setState(() => _pageOffset = _pageCtrl.page ?? 0);
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.books.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 320,
      child: PageView.builder(
        controller: _pageCtrl,
        itemCount: widget.books.length,
        itemBuilder: (_, i) => _buildPage(context, i),
      ),
    );
  }

  Widget _buildPage(BuildContext context, int index) {
    final book = widget.books[index];
    final isPremium = book.rating >= 4.5;
    final pagePos = index - _pageOffset;
    final tiltAngle = pagePos * 0.12;
    final parallaxBgOffset = pagePos * 30;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, _, _) =>
                BookDetailScreen(book: book, onRefresh: widget.onRefresh),
            transitionsBuilder: (_, anim, _, child) {
              final curve =
                  CurvedAnimation(parent: anim, curve: AppCurves.premiumSpring);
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
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  PremiumBookCover(
                    book: book,
                    heroTag: 'book_cover_${book.id}',
                    borderRadius: AppSizes.radiusLg,
                    externalTilt: tiltAngle.clamp(-0.3, 0.3),
                    parallaxOffset: parallaxBgOffset,
                    showSpineShadow: true,
                    bottomOverlay: Container(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 10),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(AppSizes.radiusLg)),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withAlpha(200),
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TelemetryRow(
                            stats: [
                              TelemetryStat(
                                icon: Icons.person_outline_rounded,
                                value: book.author,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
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
                                icon: Icons.calendar_today_rounded,
                                value: '${book.year}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Premium badge
                  if (isPremium)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: PremiumBadge.premium(),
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
