import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/book.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../theme/app_curves.dart';
import '../widgets/premium_chip.dart';
import '../widgets/featured_carousel.dart';
import '../widgets/floating_shelf_card.dart';

class BookListScreen extends StatefulWidget {
  final VoidCallback? onNavigateToProfile;

  const BookListScreen({super.key, this.onNavigateToProfile});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen>
    with TickerProviderStateMixin {
  List<Book> _books = [];
  List<String> _categories = ['Semua'];
  String _selectedCategory = 'Semua';
  String _selectedStatus = 'Semua';
  bool _favoriteOnly = false;
  String _sortBy = 'createdAt';
  String _sortOrder = 'DESC';
  String _searchQuery = '';
  bool _loading = true;
  final _searchController = TextEditingController();
  late AnimationController _staggerCtrl;

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _staggerCtrl.dispose();
    super.dispose();
  }

  static const _statuses = [
    'Semua',
    'Belum Dibaca',
    'Sedang Dibaca',
    'Sudah Dibaca'
  ];

  static const _sortOptions = [
    ('createdAt', 'Tanggal'),
    ('title', 'Judul'),
    ('rating', 'Rating'),
    ('year', 'Tahun'),
    ('pageCount', 'Halaman'),
  ];

  Future<void> _loadData() async {
    try {
      final db = DatabaseHelper.instance;
      final books = await db.getFilteredBooks(
        category: _selectedCategory,
        searchQuery: _searchQuery,
        status: _selectedStatus == 'Semua' ? null : _selectedStatus,
        favoriteOnly: _favoriteOnly ? true : null,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
      );
      if (!mounted) return;
      final cats = await db.getCategories();
      if (!mounted) return;
      if (!mounted) return;
      setState(() {
        _books = books;
        _categories = ['Semua', ...cats];
        _loading = false;
      });
      _staggerCtrl.forward(from: 0);
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat data: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showSortMenu() {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'URUTKAN',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              ..._sortOptions.map((opt) {
                final field = opt.$1;
                final label = opt.$2;
                final isSelected = _sortBy == field;
                return Column(
                  children: [
                    ListTile(
                      dense: true,
                      leading: Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: isSelected
                            ? cs.secondary
                            : AppColors.textMuted,
                        size: 18,
                      ),
                      title: Text(
                        label,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.arrow_upward_rounded,
                                    color: _sortOrder == 'ASC'
                                        ? cs.tertiary
                                        : AppColors.textMuted,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _sortBy = field;
                                      _sortOrder = 'ASC';
                                    });
                                    _loadData();
                                    Navigator.pop(ctx);
                                  },
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.arrow_downward_rounded,
                                    color: _sortOrder == 'DESC'
                                        ? cs.tertiary
                                        : AppColors.textMuted,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _sortBy = field;
                                      _sortOrder = 'DESC';
                                    });
                                    _loadData();
                                    Navigator.pop(ctx);
                                  },
                                ),
                              ],
                            )
                          : null,
                      onTap: () {
                        setState(() {
                          _sortBy = field;
                          _sortOrder = 'DESC';
                        });
                        _loadData();
                        Navigator.pop(ctx);
                      },
                    ),
                    if (opt != _sortOptions.last)
                      Divider(
                        height: 1,
                        color: AppColors.glassBorder,
                      ),
                  ],
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final featuredBooks = _books.take(5).toList();
    final shelfBooks = _books.length > 5 ? _books.sublist(5) : <Book>[];

    final headerSlivers = <Widget>[
      SliverToBoxAdapter(child: _buildHeader(context, cs, _books.length)),
      SliverToBoxAdapter(child: _buildSearchBar(context, cs)),
      SliverToBoxAdapter(child: _buildCategoryChips(context, cs)),
      SliverToBoxAdapter(child: _buildStatusChips(context, cs)),
      const SliverToBoxAdapter(child: SizedBox(height: 32)),
    ];

    List<Widget> contentSlivers;
    if (_loading) {
      contentSlivers = [
        const SliverToBoxAdapter(child: _ShimmerContent()),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ];
    } else if (_books.isEmpty) {
      contentSlivers = const [
        SliverFillRemaining(hasScrollBody: false, child: _EmptyState()),
      ];
    } else {
      contentSlivers = [
        if (featuredBooks.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: FeaturedCarousel(
                books: featuredBooks,
                onRefresh: _loadData,
              ),
            ),
          ),
        if (shelfBooks.isNotEmpty) ...[
          SliverToBoxAdapter(child: _shelfHeader(cs, shelfBooks.length)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FloatingShelfCard(
                    book: shelfBooks[i],
                    onRefresh: _loadData,
                    index: i,
                    staggerValue: _staggerCtrl.value,
                  ),
                ),
                childCount: shelfBooks.length,
              ),
            ),
          ),
        ],
      ];
    }

    final scrollView = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [...headerSlivers, ...contentSlivers],
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: _loading || _books.isEmpty
            ? scrollView
            : RefreshIndicator(onRefresh: _loadData, child: scrollView),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme cs, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KOLEKSI',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: 3,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$total buku tersedia',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: widget.onNavigateToProfile,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    cs.secondary.withAlpha(30),
                    cs.secondary.withAlpha(10),
                  ],
                ),
                border: Border.all(
                  color: cs.secondary.withAlpha(60),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.person_outline_rounded,
                color: cs.secondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: AppColors.glassBg,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (v) {
            _searchQuery = v;
            _loadData();
          },
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
          ),
          decoration: InputDecoration(
            hintText: 'Cari judul atau penulis...',
            hintStyle: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: cs.secondary,
              size: 18,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: AppColors.textMuted, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      _searchQuery = '';
                      _loadData();
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(BuildContext context, ColorScheme cs) {
    if (_categories.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 40,
      margin: const EdgeInsets.only(top: 16),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = _categories[i];
          final sel = cat == _selectedCategory;
          return GestureDetector(
            onTap: () {
              _selectedCategory = cat;
              _loadData();
            },
            child: AnimatedContainer(
              duration: AppCurves.durationNormal,
              curve: AppCurves.premiumSpring,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                gradient: sel
                    ? LinearGradient(
                        colors: [
                          cs.secondary,
                          cs.secondary.withAlpha(200),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: sel ? null : AppColors.glassBg,
                border: Border.all(
                  color: sel
                      ? Colors.transparent
                      : AppColors.glassBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    cat,
                    style: TextStyle(
                      color: sel
                          ? cs.onSecondary
                          : AppColors.textSecondary,
                      fontWeight:
                          sel ? FontWeight.w700 : FontWeight.normal,
                      fontSize: 11,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChips(BuildContext context, ColorScheme cs) {
    return Container(
      height: 36,
      margin: const EdgeInsets.only(top: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _statuses.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final st = _statuses[i];
          final sel = st == _selectedStatus;
          final chipStyle = st == 'Semua'
              ? PremiumChipStyle.neutral
              : statusToChipStyle(st);
          final color = switch (chipStyle) {
            PremiumChipStyle.cyan => AppColors.cyan,
            PremiumChipStyle.gold => AppColors.teal,
            PremiumChipStyle.green => AppColors.success,
            PremiumChipStyle.error => AppColors.error,
            PremiumChipStyle.neutral => cs.secondary,
          };
          return GestureDetector(
            onTap: () {
              _selectedStatus = st;
              _loadData();
            },
            child: AnimatedContainer(
              duration: AppCurves.durationNormal,
              curve: AppCurves.premiumSpring,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                gradient: sel
                    ? LinearGradient(
                        colors: [color, color.withAlpha(200)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: sel ? null : AppColors.glassBg,
                border: Border.all(
                  color: sel ? Colors.transparent : AppColors.glassBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    st,
                    style: TextStyle(
                      color: sel
                          ? Colors.white
                          : AppColors.textSecondary.withAlpha(180),
                      fontWeight:
                          sel ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _shelfHeader(ColorScheme cs, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color: cs.secondary,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'SEMUA KOLEKSI',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '($count)',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              onTap: () {
                _favoriteOnly = !_favoriteOnly;
                _loadData();
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _favoriteOnly
                      ? AppColors.error.withAlpha(25)
                      : AppColors.glassBg,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  border: Border.all(
                    color: _favoriteOnly
                        ? AppColors.error.withAlpha(80)
                        : AppColors.glassBorder,
                  ),
                ),
                child: Icon(
                  _favoriteOnly
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _favoriteOnly ? AppColors.error : AppColors.textSecondary,
                  size: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              onTap: _showSortMenu,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.glassBg,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Icon(
                  Icons.sort_rounded,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              onTap: _loadData,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.glassBg,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Empty state
// ────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.glassBg,
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Icon(
              Icons.search_off_rounded,
              size: 36,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Buku tidak ditemukan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba kata kunci atau kategori lain',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Shimmer loading for carousel + shelf
// ────────────────────────────────────────────
class _ShimmerContent extends StatefulWidget {
  const _ShimmerContent();

  @override
  State<_ShimmerContent> createState() => _ShimmerContentState();
}

class _ShimmerContentState extends State<_ShimmerContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) {
        final pulse = 0.7 + 0.3 * _ctrl.value;
        final shimmerAlpha = (pulse * 255).round().clamp(60, 255);
        return Column(
          children: [
            SizedBox(
              height: 280,
              child: PageView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 3,
                itemBuilder: (_, _) =>
                    _ShimmerCarouselPage(shimmerAlpha: shimmerAlpha),
              ),
            ),
            _shelfShimmerDivider(),
            for (int i = 0; i < 4; i++)
              _ShimmerShelfCard(shimmerAlpha: shimmerAlpha),
          ],
        );
      },
    );
  }

  Widget _shelfShimmerDivider() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.glassBorder,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 140,
            height: 11,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: AppColors.glassBorder,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerCarouselPage extends StatelessWidget {
  final int shimmerAlpha;
  const _ShimmerCarouselPage({required this.shimmerAlpha});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          color: AppColors.glassBg,
          border: Border.all(color: AppColors.glassBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.surfaceLight.withAlpha(shimmerAlpha),
              ),
            ),
            Container(
              height: 60,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 10,
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 180),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: AppColors.surfaceLight.withAlpha(shimmerAlpha),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 8,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: AppColors.surfaceLight.withAlpha((shimmerAlpha * 0.7).round()),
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

class _ShimmerShelfCard extends StatelessWidget {
  final int shimmerAlpha;
  const _ShimmerShelfCard({required this.shimmerAlpha});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 5, 24, 5),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          color: AppColors.glassBg,
          border: Border.all(color: AppColors.glassBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Container(
              width: 90,
              height: double.infinity,
              color: AppColors.surfaceLight.withAlpha(shimmerAlpha),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 10,
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 200),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: AppColors.surfaceLight.withAlpha(shimmerAlpha),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 8,
                      width: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: AppColors.surfaceLight.withAlpha((shimmerAlpha * 0.7).round()),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      height: 2,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1),
                        color: AppColors.surfaceLight.withAlpha((shimmerAlpha * 0.5).round()),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.surfaceLight.withAlpha((shimmerAlpha * 0.6).round()),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          height: 7,
                          width: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: AppColors.surfaceLight.withAlpha((shimmerAlpha * 0.6).round()),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
