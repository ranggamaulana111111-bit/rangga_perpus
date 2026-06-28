import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/glass_container.dart';
import '../widgets/section_header.dart';

import '../widgets/hover_widget.dart';
import '../widgets/animated_icon.dart';
import 'book_form_screen.dart';
import 'borrower_list_screen.dart';
import 'stats_screen.dart';
import 'report_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToKoleksi;
  final VoidCallback? onNavigateToProfil;

  const HomeScreen({
    super.key,
    this.onNavigateToKoleksi,
    this.onNavigateToProfil,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseHelper.instance;
  int _bookCount = 0;
  int _categoryCount = 0;
  int _activeLoanCount = 0;
  List<Map<String, dynamic>> _pendingLoans = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final bookCount = await _db.getBookCount();
    final categoryCount = await _db.getCategoryCount();
    final activeLoanCount = await _db.getActiveLoanCount();
    final pending = await _db.getPendingLoans();
    if (mounted) {
      setState(() {
        _bookCount = bookCount;
        _categoryCount = categoryCount;
        _activeLoanCount = activeLoanCount;
        _pendingLoans = pending;
      });
    }
  }

  String _formatDate(String iso) {
    try {
      return DateFormat('dd MMM yyyy', 'id').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }

  Future<void> _confirmLoan(int loanId) async {
    await _db.confirmLoan(loanId);
    _loadStats();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Peminjaman dikonfirmasi'),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _rejectLoan(int loanId, String bookTitle) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.glassBorder),
        ),
        title: const Text('Tolak Peminjaman',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Tolak peminjaman "$bookTitle"?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Tolak', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await _db.rejectLoan(loanId);
    _loadStats();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.delete_rounded, color: Colors.white),
            SizedBox(width: 12),
            Text('Peminjaman ditolak'),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BERANDA',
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
                            'Perpustakaan Digital',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PulsingIcon(
                      icon: Icons.auto_stories_rounded,
                      color: cs.secondary,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                Row(
                  children: [
                    Expanded(child: _statCard(
                      icon: Icons.auto_stories_rounded,
                      value: '$_bookCount',
                      label: 'Total\nBuku',
                      color: cs.primary,
                      bgIcon: Icons.menu_book_rounded,
                    )),
                    SizedBox(width: AppSizes.spaceSm),
                    Expanded(child: _statCard(
                      icon: Icons.category_rounded,
                      value: '$_categoryCount',
                      label: 'Kategori',
                      color: cs.secondary,
                      bgIcon: Icons.dashboard_rounded,
                    )),
                    SizedBox(width: AppSizes.spaceSm),
                    Expanded(child: _statCard(
                      icon: Icons.hourglass_top_rounded,
                      value: '$_activeLoanCount',
                      label: 'Dipinjam',
                      color: cs.tertiary,
                      bgIcon: Icons.swap_vert_rounded,
                    )),
                  ],
                ),
                const SizedBox(height: 32),

                // ── Pending Loan Requests ──
                if (_pendingLoans.isNotEmpty) ...[
                  SectionHeader(
                    title: 'Permintaan Peminjaman',
                    subtitle: '${_pendingLoans.length} menunggu',
                    accentColor: AppColors.warning,
                  ),
                  const SizedBox(height: 16),
                  ..._pendingLoans.asMap().entries.map(
                        (e) => _buildPendingCard(e.value, cs),
                      ),
                  const SizedBox(height: 32),
                ],

                SectionHeader(
                  title: 'Menu Cepat',
                  barWidth: 18,
                  accentColor: cs.secondary,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(child: _menuCard(Icons.auto_stories_rounded, 'Koleksi', () => widget.onNavigateToKoleksi?.call(), cs)),
                    SizedBox(width: AppSizes.spaceSm),
                    Expanded(child: _menuCard(Icons.add_rounded, 'Tambah', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookFormScreen(),
                        ),
                      ).then((_) => _loadStats());
                    }, cs)),
                    SizedBox(width: AppSizes.spaceSm),
                    Expanded(child: _menuCard(Icons.people_outline_rounded, 'Peminjam', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BorrowerListScreen(),
                        ),
                      ).then((_) => _loadStats());
                    }, cs)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _menuCard(Icons.person_outline_rounded, 'Profil', () => widget.onNavigateToProfil?.call(), cs)),
                    SizedBox(width: AppSizes.spaceSm),
                    Expanded(child: _menuCard(Icons.bar_chart_rounded, 'Grafik', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StatsScreen(),
                        ),
                      );
                    }, cs)),
                    SizedBox(width: AppSizes.spaceSm),
                    Expanded(child: _menuCard(Icons.assignment_rounded, 'Laporan', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ReportScreen(),
                        ),
                      );
                    }, cs)),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
            ),
          ),
    );
  }

  Widget _buildPendingCard(Map<String, dynamic> loan, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.surfaceLight.withAlpha(90),
          border: Border.all(color: AppColors.warning.withAlpha(50)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44, height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                      colors: [const Color(0xFF1A237E), const Color(0xFF4A148C)],
                    ),
                  ),
                  child: Center(
                    child: Icon(Icons.menu_book_rounded,
                        color: Colors.white38, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan['bookTitle'] ?? 'Unknown',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        loan['bookAuthor'] ?? '',
                        style: TextStyle(
                          color: AppColors.primary.withAlpha(180),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.warning.withAlpha(25),
                  ),
                  child: Text(
                    'Menunggu',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.person_rounded,
                    size: 14, color: AppColors.secondary),
                const SizedBox(width: 6),
                Text(
                  '${loan['borrowerName'] ?? '-'} (${loan['borrowerPhone'] ?? '-'})',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                    size: 13, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  'Diminta: ${_formatDate(loan['borrowDate'])}',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmLoan(loan['id'] as int),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Setujui',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: () => _rejectLoan(
                          loan['id'] as int, loan['bookTitle'] as String),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Tolak',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(color: AppColors.error.withAlpha(100)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required IconData bgIcon,
  }) {
    return HoverWidget(
      scaleEnd: 1.04,
      glowOpacity: 0.12,
      glowColor: color,
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        child: Stack(
          children: [
            Positioned(
              right: -6,
              bottom: -4,
              child: Icon(
                bgIcon,
                size: 52,
                color: color.withAlpha(18),
              ),
            ),
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withAlpha(20),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: color,
                    height: 1.1,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 24,
                  height: 2,
                  decoration: BoxDecoration(
                    color: color.withAlpha(60),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9,
                    letterSpacing: 1.2,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(IconData icon, String label, VoidCallback onTap, ColorScheme cs) {
    return HoverWidget(
      scaleEnd: 1.04,
      glowOpacity: 0.1,
      glowColor: cs.tertiary,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withAlpha(8),
              Colors.white.withAlpha(3),
            ],
          ),
          border: Border.all(
            color: AppColors.glassBorder,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: cs.primary, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10,
                letterSpacing: 0.5,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
