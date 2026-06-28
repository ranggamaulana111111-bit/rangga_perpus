import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';
import 'book_reader_screen.dart';

class MyBooksScreen extends StatefulWidget {
  final Borrower borrower;

  const MyBooksScreen({super.key, required this.borrower});

  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _pendingLoans = [];
  List<Map<String, dynamic>> _activeLoans = [];
  List<Map<String, dynamic>> _historyLoans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final data =
        await _db.getLoansWithDetailsByBorrower(widget.borrower.id!);
    final pending = data.where((l) => l['status'] == 'Menunggu Konfirmasi').toList();
    final active = data.where((l) => l['status'] == 'Dipinjam').toList();
    final history = data.where((l) => l['status'] != 'Dipinjam' && l['status'] != 'Menunggu Konfirmasi').toList();
    if (mounted) {
      setState(() {
        _pendingLoans = pending;
        _activeLoans = active;
        _historyLoans = history;
        _loading = false;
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
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(theme),
                        const SizedBox(height: 24),
                        if (_pendingLoans.isNotEmpty) ...[
                          _buildSectionHeader(
                            'Menunggu Konfirmasi',
                            _pendingLoans.length,
                            AppColors.warning,
                          ),
                          const SizedBox(height: 10),
                          ..._pendingLoans.map(
                              (l) => _buildLoanCard(l, 'pending', theme)),
                          const SizedBox(height: 24),
                        ],
                        _buildSectionHeader(
                          'Sedang Dipinjam',
                          _activeLoans.length,
                          AppColors.secondary,
                        ),
                        const SizedBox(height: 10),
                        if (_activeLoans.isEmpty)
                          _buildEmptyState(
                            'Belum ada buku yang dipinjam',
                            Icons.menu_book_rounded,
                          )
                        else
                          ..._activeLoans.map(
                              (l) => _buildLoanCard(l, 'active', theme)),
                        const SizedBox(height: 28),
                        _buildSectionHeader(
                          'Riwayat',
                          _historyLoans.length,
                          AppColors.textMuted,
                        ),
                        const SizedBox(height: 10),
                        if (_historyLoans.isEmpty)
                          _buildEmptyState(
                            'Belum ada riwayat peminjaman',
                            Icons.history_rounded,
                          )
                        else
                          ..._historyLoans.map(
                              (l) => _buildLoanCard(l, 'history', theme)),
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
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.secondary, AppColors.secondary.withAlpha(180)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withAlpha(70),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.book_rounded,
              color: AppColors.textPrimary, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Buku Saya',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                '${_activeLoans.length + _pendingLoans.length} sedang dipinjam',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withAlpha(160),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: color.withAlpha(25),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String msg, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 48, color: AppColors.textMuted.withAlpha(80)),
            const SizedBox(height: 12),
            Text(
              msg,
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanCard(
      Map<String, dynamic> loan, String type, ThemeData theme) {
    final isActive = type == 'active';
    final isPending = type == 'pending';
    final statusColor = isPending
        ? AppColors.warning
        : isActive
            ? AppColors.secondary
            : AppColors.success;
    final overdue = isActive &&
        DateTime.parse(loan['dueDate'] as String)
            .isBefore(DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.surfaceLight.withAlpha(90),
          border: Border.all(
            color: isPending
                ? AppColors.warning.withAlpha(60)
                : overdue
                    ? AppColors.error.withAlpha(60)
                    : isActive
                        ? AppColors.secondary.withAlpha(40)
                        : AppColors.glassBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book info row
            Row(
              children: [
                Container(
                  width: 48,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1A237E),
                        const Color(0xFF4A148C),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(Icons.menu_book_rounded,
                        color: Colors.white38, size: 22),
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
                          color: AppColors.secondary.withAlpha(180),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${loan['bookPages'] ?? '-'} halaman',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: isPending
                        ? AppColors.warning.withAlpha(25)
                        : overdue
                            ? AppColors.error.withAlpha(25)
                            : statusColor.withAlpha(20),
                  ),
                  child: Text(
                    isPending ? 'Menunggu' : (overdue ? 'Terlambat' : (loan['status'] as String)),
                    style: TextStyle(
                      color: isPending
                          ? AppColors.warning
                          : overdue
                              ? AppColors.error
                              : statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Dates
            Row(
              children: [
                _dateChip(Icons.calendar_today_rounded,
                    _formatDate(loan['borrowDate']), AppColors.primary),
                const SizedBox(width: 8),
                _dateChip(
                    Icons.event_rounded,
                    _formatDate(loan['dueDate']),
                    overdue ? AppColors.error : AppColors.warning),
              ],
            ),
            if (loan['returnDate'] != null) ...[
              const SizedBox(height: 6),
              _dateChip(Icons.check_circle_rounded,
                  'Kembali: ${_formatDate(loan['returnDate'])}', AppColors.success),
            ],
            // Action buttons
            if (isActive) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _openBook(loan['bookId'] as int);
                        },
                        icon: const Icon(Icons.auto_stories_rounded, size: 16),
                        label: const Text('Baca',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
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
                      height: 38,
                      child: OutlinedButton.icon(
                        onPressed: () => _returnBook(loan['id'] as int),
                        icon: const Icon(Icons.undo_rounded, size: 16),
                        label: const Text('Kembalikan',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.success,
                          side: BorderSide(color: AppColors.success.withAlpha(100)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (isPending) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.warning.withAlpha(15),
                ),
                child: Row(
                  children: [
                    Icon(Icons.hourglass_empty_rounded,
                        size: 16, color: AppColors.warning),
                    const SizedBox(width: 8),
                    Text(
                      'Menunggu konfirmasi admin',
                      style: TextStyle(
                        color: AppColors.warning,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _dateChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withAlpha(15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openBook(int bookId) async {
    final book = await _db.getBookById(bookId);
    if (book == null || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookReaderScreen(book: book),
      ),
    );
  }

  Future<void> _returnBook(int loanId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.glassBorder),
        ),
        title: const Text('Kembalikan Buku',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Apakah kamu yakin ingin mengembalikan buku ini?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Kembalikan',
                style: TextStyle(color: AppColors.success)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await _db.returnLoan(loanId);
    _loadData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Buku berhasil dikembalikan'),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
