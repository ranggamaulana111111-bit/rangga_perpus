import 'package:flutter/material.dart';
import '../models/book.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'premium_book_cover.dart';
import 'glass_container.dart';
import 'hover_widget.dart';

class BorrowerBookCard extends StatelessWidget {
  final Book book;
  final int borrowerId;
  final VoidCallback onTap;

  const BorrowerBookCard({
    super.key,
    required this.book,
    required this.borrowerId,
    required this.onTap,
  });

  bool get _isPremium => book.rating >= 4.5;

  @override
  Widget build(BuildContext context) {
    return HoverWidget(
      scaleEnd: 1.02,
      glowOpacity: 0.08,
      glowColor: _isPremium ? AppColors.teal : AppColors.cyan,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(top: 40),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            GlassContainer(
              padding: const EdgeInsets.all(0),
              borderRadius: AppSizes.radiusMd,
              blurIntensity: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 140),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title.toUpperCase(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: 0.8,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.star_rounded,
                                size: 14, color: AppColors.teal),
                            const SizedBox(width: 3),
                            Text(
                              book.rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.teal,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.cyan.withAlpha(60),
                                    AppColors.cyan.withAlpha(25),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                border: Border.all(
                                    color: AppColors.cyan.withAlpha(90)),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.cyan.withAlpha(50),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Text(
                                'PINJAM BUKU',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.cyan,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -4,
              left: -10,
              right: -10,
              child: PremiumBookCover(
                book: book,
                heroTag: 'borrower_cover_${book.id}',
                borderRadius: AppSizes.radiusMd,
                showSpineShadow: true,
                height: 190,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
