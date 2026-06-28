import 'dart:io' show File;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';

class BookLoanScreen extends StatefulWidget {
  final Book book;

  const BookLoanScreen({super.key, required this.book});

  @override
  State<BookLoanScreen> createState() => _BookLoanScreenState();
}

class _BookLoanScreenState extends State<BookLoanScreen> {
  final _db = DatabaseHelper.instance;
  List<Borrower> _borrowers = [];
  List<Map<String, dynamic>> _loans = [];
  Loan? _activeLoan;
  List<Map<String, dynamic>> _pendingLoans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final loans = await _db.getLoansWithDetailsByBook(widget.book.id!);
    final active = await _db.getActiveLoanByBook(widget.book.id!);
    final borrowers = await _db.getBorrowers();
    final pending = loans.where((l) => l['status'] == 'Menunggu Konfirmasi').toList();
    final all = loans.where((l) => l['status'] != 'Menunggu Konfirmasi').toList();
    setState(() {
      _loans = all;
      _activeLoan = active;
      _borrowers = borrowers;
      _pendingLoans = pending;
      _loading = false;
    });
  }

  Future<void> _returnBook(Loan loan) async {
    final now = DateTime.now().toIso8601String();
    final updated = loan.copyWith(
      returnDate: now,
      status: 'Dikembalikan',
    );
    await _db.updateLoan(updated);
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
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  void _showBorrowDialog() {
    if (_borrowers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 12),
              Text('Tidak ada peminjam. Tambahkan peminjam terlebih dahulu'),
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

    int? selectedId = _borrowers.first.id;
    DateTime borrowDate = DateTime.now();
    DateTime dueDate = DateTime.now().add(const Duration(days: 14));
    final notesCtrl = TextEditingController();
    bool saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppColors.glassBorder),
          ),
          title: const Text('Pinjam Buku',
              style: TextStyle(color: AppColors.textPrimary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.book.title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Peminjam',
                    style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: AppColors.surfaceLight.withAlpha(120),
                    border: Border.all(
                        color: AppColors.primary.withAlpha(40)),
                  ),
                  child: DropdownButtonFormField<int>(
                    value: selectedId,
                    dropdownColor: AppColors.bgMid,
                    style:
                        const TextStyle(color: AppColors.textPrimary),
                    items: _borrowers.map((b) {
                      return DropdownMenuItem(
                        value: b.id,
                        child: Text('${b.name} (${b.phone})'),
                      );
                    }).toList(),
                    onChanged: (v) =>
                        setDialogState(() => selectedId = v),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _dateField(
                  ctx,
                  'Tanggal Pinjam',
                  borrowDate,
                  (d) => setDialogState(() => borrowDate = d),
                ),
                const SizedBox(height: 12),
                _dateField(
                  ctx,
                  'Jatuh Tempo',
                  dueDate,
                  (d) => setDialogState(() => dueDate = d),
                ),
                const SizedBox(height: 16),
                const Text('Catatan (opsional)',
                    style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: AppColors.surfaceLight.withAlpha(120),
                    border: Border.all(
                        color: AppColors.primary.withAlpha(40)),
                  ),
                  child: TextFormField(
                    controller: notesCtrl,
                    style:
                        const TextStyle(color: Colors.white),
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Opsional...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() => saving = true);
                      final loan = Loan(
                        bookId: widget.book.id!,
                        borrowerId: selectedId!,
                        borrowDate:
                            borrowDate.toIso8601String(),
                        dueDate:
                            dueDate.toIso8601String(),
                        notes: notesCtrl.text.trim().isEmpty
                            ? null
                            : notesCtrl.text.trim(),
                      );
                      await _db.insertLoan(loan);
                      if (ctx.mounted) Navigator.pop(ctx);
                      _loadData();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.white),
                              SizedBox(width: 12),
                              Text('Buku berhasil dipinjam'),
                            ],
                          ),
                          backgroundColor:
                              AppColors.success,
                          behavior:
                              SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14)),
                        ),
                      );
                    },
              child: Text(
                'Pinjam',
                style: TextStyle(
                  color: saving
                      ? AppColors.textMuted
                      : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateField(
    BuildContext ctx,
    String label,
    DateTime date,
    ValueChanged<DateTime> onPicked,
  ) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: ctx,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme:
                    Theme.of(context).colorScheme.copyWith(
                          primary: AppColors.primary,
                        ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) onPicked(picked);
      },
      child: Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.surfaceLight.withAlpha(120),
          border:
              Border.all(color: AppColors.primary.withAlpha(40)),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded,
                size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Text(
              '$label: ${DateFormat('dd/MM/yyyy').format(date)}',
              style: const TextStyle(
                  color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peminjaman'),
      ),
      body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Book info card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: AppColors.glassGradient,
                        border: Border.all(
                            color: AppColors.glassBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 72,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(4),
                              color: widget.book.coverColor1,
                            ),
                            child: widget.book.coverImageUrl != null
                                ? ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(4),
                                    child: _buildCoverPreview(
                                        widget.book.coverImageUrl!),
                                  )
                                : Center(
                                    child: Text(
                                      widget.book.title
                                          .split(' ')
                                          .take(2)
                                          .map((w) => w[0])
                                          .join(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.book.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    letterSpacing: 0.3,
                                  ),
                                  maxLines: 2,
                                  overflow:
                                      TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.book.author,
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Status + action
                    if (_activeLoan != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(16),
                          color: AppColors.warning.withAlpha(25),
                          border: Border.all(
                              color:
                                  AppColors.warning.withAlpha(60)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                color: AppColors.warning),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sedang Dipinjam',
                                    style: TextStyle(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Jatuh tempo: ${DateFormat('dd MMM yyyy').format(
                                      DateTime.parse(
                                          _activeLoan!.dueDate),
                                    )}',
                                    style: TextStyle(
                                      color: AppColors.warning
                                          .withAlpha(180),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  _returnBook(_activeLoan!),
                              child: const Text(
                                'Kembalikan',
                                style: TextStyle(
                                    color: AppColors.success),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Pending requests
                    if (_pendingLoans.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: AppColors.warning.withAlpha(20),
                          border: Border.all(
                              color: AppColors.warning.withAlpha(50)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.hourglass_empty_rounded,
                                    size: 18, color: AppColors.warning),
                                const SizedBox(width: 8),
                                Text(
                                  'Permintaan Peminjaman',
                                  style: TextStyle(
                                    color: AppColors.warning,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ..._pendingLoans.map((pl) {
                              final name = pl['borrowerName'] ?? '-';
                              final phone = pl['borrowerPhone'] ?? '-';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(name,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 13)),
                                          Text(phone,
                                              style: TextStyle(
                                                  color:
                                                      AppColors.textMuted,
                                                  fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        await _db.confirmLoan(
                                            pl['id'] as int);
                                        _loadData();
                                      },
                                      child: const Text('Setujui',
                                          style: TextStyle(
                                              color: AppColors.success)),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        final confirm =
                                            await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            backgroundColor:
                                                AppColors.surface,
                                            shape:
                                                RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      14),
                                              side: BorderSide(
                                                  color: AppColors
                                                      .glassBorder),
                                            ),
                                            title: const Text('Tolak',
                                                style: TextStyle(
                                                    color: AppColors
                                                        .textPrimary)),
                                            content: const Text(
                                              'Tolak permintaan ini?',
                                              style: TextStyle(
                                                  color: AppColors
                                                      .textSecondary),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(
                                                        ctx, false),
                                                child: const Text('Batal'),
                                              ),
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(
                                                        ctx, true),
                                                child: Text('Tolak',
                                                    style: TextStyle(
                                                        color: AppColors
                                                            .error)),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          await _db.rejectLoan(
                                              pl['id'] as int);
                                          _loadData();
                                        }
                                      },
                                      child: const Text('Tolak',
                                          style: TextStyle(
                                              color: AppColors.error)),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Borrow button
                    if (_activeLoan == null)
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _showBorrowDialog,
                          icon: const Icon(
                              Icons.arrow_forward_rounded),
                          label: const Text('Pinjamkan Buku'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor:
                                AppColors.textPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Loan history
                    Text(
                      'Riwayat Peminjaman',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_loans.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 32),
                          child: Text(
                            'Belum ada riwayat peminjaman',
                            style: TextStyle(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      )
                    else
                      ..._loans.map((m) {
                            final loan = Loan.fromMap(m);
                            return _LoanHistoryCard(
                              loan: loan,
                              onReturn: loan.status == 'Dipinjam'
                                  ? () => _returnBook(loan)
                                  : null,
                            );
                          }),
                  ],
                ),
              ),
    );
  }

  Widget _buildCoverPreview(String url) {
    if (url.startsWith('http')) {
      return Image.network(
        url,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: widget.book.coverColor1,
        ),
      );
    }
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: widget.book.coverColor1,
        ),
      );
    }
    return Image.file(
      File(url),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: widget.book.coverColor1,
      ),
    );
  }
}

class _LoanHistoryCard extends StatelessWidget {
  final Loan loan;
  final VoidCallback? onReturn;

  const _LoanHistoryCard({
    required this.loan,
    this.onReturn,
  });

  String _formatDate(String iso) {
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final returned = loan.status == 'Dikembalikan';
    final overdue = !returned &&
        DateTime.parse(loan.dueDate).isBefore(DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.surfaceLight.withAlpha(60),
          border: Border.all(
            color: returned
                ? AppColors.success.withAlpha(40)
                : overdue
                    ? Colors.red.withAlpha(40)
                    : AppColors.warning.withAlpha(40),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: returned
                    ? AppColors.success.withAlpha(25)
                    : AppColors.warning.withAlpha(25),
              ),
              child: Icon(
                returned
                    ? Icons.check_circle_outline_rounded
                    : Icons.hourglass_top_rounded,
                size: 20,
                color: returned ? AppColors.success : AppColors.warning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    returned ? 'Dikembalikan' : 'Dipinjam',
                    style: TextStyle(
                      color: returned
                          ? AppColors.success
                          : overdue
                              ? Colors.red
                              : AppColors.warning,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Pinjam: ${_formatDate(loan.borrowDate)}',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    returned
                        ? 'Kembali: ${_formatDate(loan.returnDate!)}'
                        : 'Jatuh tempo: ${_formatDate(loan.dueDate)}',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (onReturn != null)
              TextButton(
                onPressed: onReturn,
                child: const Text(
                  'Kembalikan',
                  style: TextStyle(color: AppColors.success, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
