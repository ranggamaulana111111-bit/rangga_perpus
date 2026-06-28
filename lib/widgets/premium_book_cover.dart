import 'dart:io' show File;
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../theme/app_curves.dart';
import 'holographic_sheen.dart';

/// Premium book cover renderer with 3D perspective tilt, realistic spine
/// shadow, studio‑lighting overlay, tap compression, and sheen.
///
/// Pass [externalTilt] from a PageView scroll offset to drive the Y‑axis
/// rotation externally (carousel). When null the cover renders flat.
class PremiumBookCover extends StatefulWidget {
  final Book book;
  final String heroTag;
  final double borderRadius;
  final double? externalTilt;
  final double? parallaxOffset;
  final VoidCallback? onTap;
  final bool showSpineShadow;
  final Widget? bottomOverlay;
  final double? width;
  final double? height;

  const PremiumBookCover({
    super.key,
    required this.book,
    required this.heroTag,
    this.borderRadius = 8,
    this.externalTilt,
    this.parallaxOffset,
    this.onTap,
    this.showSpineShadow = true,
    this.bottomOverlay,
    this.width,
    this.height,
  });

  @override
  State<PremiumBookCover> createState() => _PremiumBookCoverState();
}

class _PremiumBookCoverState extends State<PremiumBookCover>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double> _pressAnim;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: AppCurves.durationFast,
    );
    _pressAnim = CurvedAnimation(
      parent: _pressCtrl,
      curve: AppCurves.premiumSpring,
    );
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  bool get _isPremium => widget.book.rating >= 4.5;

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final tilt = widget.externalTilt ?? 0.0;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0008)
      ..rotateY(tilt * 0.5)
      ..rotateX(-tilt * 0.15);

    return AnimatedBuilder(
      animation: _pressAnim,
      builder: (_, _) {
        final scale = 1.0 - (1.0 - _pressAnim.value) * 0.03;
        final shadowIntensity = 0.15 + _pressAnim.value * 0.2;

        return Transform.scale(
          scale: scale,
          child: Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: Listener(
              onPointerDown: (_) => _pressCtrl.forward(),
              onPointerUp: (_) => _pressCtrl.reverse(),
              onPointerCancel: (_) => _pressCtrl.reverse(),
              child: Hero(
                tag: widget.heroTag,
                child: Container(
                  width: widget.width,
                  height: widget.height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha((120 * (1 + shadowIntensity)).round().clamp(0, 255)),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: book.coverColor1.withAlpha(
                          (25 * (1 + shadowIntensity * 0.5)).round().clamp(0, 255),
                        ),
                        blurRadius: 20,
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      // Cover art
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: _coverContent(book),
                        ),
                      ),

                      // Spine shadow (left‑edge)
                      if (widget.showSpineShadow)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          width: 18,
                          child: IgnorePointer(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Colors.black.withAlpha(100),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Studio‑lighting overlay
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(widget.borderRadius),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withAlpha(8),
                                  Colors.transparent,
                                  Colors.black.withAlpha(60),
                                ],
                                stops: const [0.0, 0.35, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Holographic sheen
                      if (_isPremium)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: HolographicSheen(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(widget.borderRadius),
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Bottom overlay slot
                      if (widget.bottomOverlay != null)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: widget.bottomOverlay!,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _coverContent(Book book) {
    Widget cover;
    if (book.coverImageUrl != null) {
      final url = book.coverImageUrl!;
      if (url.startsWith('http')) {
        cover = Image.network(
          url,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _gradientCover(book),
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : _gradientCover(book),
        );
      } else if (url.startsWith('assets/')) {
        cover = Image.asset(
          url,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _gradientCover(book),
        );
      } else {
        cover = Image.file(
          File(url),
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _gradientCover(book),
        );
      }
    } else {
      cover = _gradientCover(book);
    }

    if (widget.parallaxOffset != null && widget.parallaxOffset != 0) {
      cover = Transform.translate(
        offset: Offset(widget.parallaxOffset!, 0),
        child: cover,
      );
    }

    return cover;
  }

  Widget _gradientCover(Book book) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [book.coverColor1, book.coverColor2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          book.title.split(' ').take(2).map((e) => e[0]).join(),
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: Colors.white.withAlpha(180),
            letterSpacing: 6,
          ),
        ),
      ),
    );
  }
}
