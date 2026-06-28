import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/borrower.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../theme/app_colors.dart';
import 'book_detail_screen.dart';
import 'borrower_form_screen.dart';

class BorrowerPortalScreen extends StatefulWidget {
  final Borrower borrower;

  const BorrowerPortalScreen({super.key, required this.borrower});

  @override
  State<BorrowerPortalScreen> createState() => _BorrowerPortalScreenState();
}

class _BorrowerPortalScreenState extends State<BorrowerPortalScreen> {
  final _db = DatabaseHelper.instance;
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
    final data = await _db.getLoansWithDetailsByBorrower(widget.borrower.id!);
    final active = data.where((l) => l['status'] == 'Dipinjam').toList();
    final history = data.where((l) => l['status'] != 'Dipinjam').toList();
    setState(() {
      _activeLoans = active;
      _historyLoans = history;
      _loading = false;
    });
  }

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return DateFormat('dd MMM yyyy', 'id').format(dt);
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.borrower;
    return Scaffold(
      appBar: AppBar(
        title: Text(b.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BorrowerFormScreen(borrower: b),
                ),
              );
              _loadData();
            },
          ),
        ],
      ),
      body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCard(b),
                      const SizedBox(height: 20),
                      _buildSectionHeader('Sedang Dipinjam',
                          _activeLoans.length, AppColors.primary),
                      const SizedBox(height: 8),
                      if (_activeLoans.isEmpty)
                        _buildEmptyState('Tidak ada buku yang sedang dipinjam')
                      else
                        ..._activeLoans.map((l) => _buildLoanCard(l)),
                      const SizedBox(height: 24),
                      _buildSectionHeader('Riwayat Peminjaman',
                          _historyLoans.length, AppColors.textMuted),
                      const SizedBox(height: 8),
                      if (_historyLoans.isEmpty)
                        _buildEmptyState('Belum ada riwayat peminjaman')
                      else
                        ..._historyLoans.map((l) => _buildLoanCard(l)),
                    ],
                  ),
                ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showBorrowBookSheet,
        backgroundColor: AppColors.secondary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Pinjam Buku',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Future<void> _showBorrowBookSheet() async {
    final books = await _db.getBooks();
    final allLoans = await _db.getLoansWithDetails();
    final borrowedIds = allLoans
        .where((l) => l['status'] == 'Dipinjam')
        .map((l) => l['bookId'] as int)
        .toSet();

    if (!mounted) return;

    final searchCtrl = TextEditingController();
    final filtered = ValueNotifier<List<Book>>(books);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.85,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (_, scrollCtrl) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.surface,
                        AppColors.surfaceLight,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: AppColors.textMuted.withAlpha(80),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            const Text('Pilih Buku',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600)),
                            const Spacer(),
                            Text('${filtered.value.length} tersedia',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          controller: searchCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Cari judul atau penulis...',
                            hintStyle: TextStyle(
                                color: AppColors.textMuted),
                            prefixIcon: Icon(Icons.search_rounded,
                                color: AppColors.primary),
                            suffixIcon: searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded,
                                        color: Colors.white54),
                                    onPressed: () {
                                      searchCtrl.clear();
                                      setSheetState(() =>
                                          filtered.value = books);
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: AppColors.surfaceLight.withAlpha(120),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (q) {
                            final f = q.isEmpty
                                ? books
                                : books
                                    .where((b) =>
                                        b.title
                                            .toLowerCase()
                                            .contains(q.toLowerCase()) ||
                                        b.author
                                            .toLowerCase()
                                            .contains(q.toLowerCase()))
                                    .toList();
                            setSheetState(() => filtered.value = f);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: filtered.value.isEmpty
                            ? Center(
                                child: Text('Buku tidak ditemukan',
                                    style: TextStyle(
                                        color: AppColors.textMuted)))
                            : ListView.builder(
                                controller: scrollCtrl,
                                padding: const EdgeInsets.fromLTRB(
                                    16, 0, 16, 24),
                                itemCount: filtered.value.length,
                                itemBuilder: (_, i) {
                                  final book = filtered.value[i];
                                  final isBorrowed =
                                      borrowedIds.contains(book.id);
                                  return _buildBookPickerItem(
                                      book, isBorrowed, () {
                                    if (!isBorrowed) {
                                      Navigator.pop(ctx);
                                      _borrowBook(book);
                                    }
                                  });
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
    searchCtrl.dispose();
  }

  Future<void> _borrowBook(Book book) async {
    final now = DateTime.now();
    final borrowDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 7)),
      lastDate: now.add(const Duration(days: 365)),
      builder: (_, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: AppColors.secondary,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (borrowDate == null || !mounted) return;

    final dueDate = await showDatePicker(
      context: context,
      initialDate: borrowDate.add(const Duration(days: 14)),
      firstDate: borrowDate,
      lastDate: borrowDate.add(const Duration(days: 365)),
      builder: (_, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: AppColors.secondary,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (dueDate == null || !mounted) return;

    final loan = Loan(
      bookId: book.id!,
      borrowerId: widget.borrower.id!,
      borrowDate: borrowDate.toIso8601String(),
      dueDate: dueDate.toIso8601String(),
      status: 'Dipinjam',
    );

    await _db.insertLoan(loan);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
                child: Text('"${book.title}" berhasil dipinjam')),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
    _loadData();
  }

  Widget _buildBookPickerItem(
      Book book, bool isBorrowed, VoidCallback onBorrow) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.surfaceLight.withAlpha(90),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  colors: [
                    book.coverColor1,
                    book.coverColor2,
                  ],
                ),
              ),
              child: const Center(
                child: Icon(Icons.menu_book_rounded,
                    color: Colors.white38, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(book.author,
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (isBorrowed)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.error.withAlpha(20),
                ),
                child: Text('Dipinjam',
                    style: TextStyle(
                        color: AppColors.error,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              )
            else
              SizedBox(
                height: 34,
                child: ElevatedButton(
                  onPressed: onBorrow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Pinjam',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(Borrower b) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            AppColors.surfaceLight.withAlpha(120),
            AppColors.surface.withAlpha(80),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary.withAlpha(30),
            child: Text(
              b.name.isNotEmpty ? b.name[0].toUpperCase() : '?',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                _infoRow(Icons.phone_rounded, b.phone),
                if (b.email != null && b.email!.isNotEmpty)
                  _infoRow(Icons.email_rounded, b.email!),
                if (b.address != null && b.address!.isNotEmpty)
                  _infoRow(Icons.location_on_rounded, b.address!),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.primary.withAlpha(20),
            ),
            child: Text(
              '${_activeLoans.length} aktif',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(text,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
        ],
      ),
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
        Text(title,
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: color.withAlpha(25),
          ),
          child: Text('$count',
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.menu_book_rounded,
                size: 40, color: AppColors.textMuted.withAlpha(80)),
            const SizedBox(height: 8),
            Text(msg,
                style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanCard(Map<String, dynamic> loan) {
    final isActive = loan['status'] == 'Dipinjam';
    final statusColor = isActive ? AppColors.success : AppColors.textMuted;
    final statusIcon = isActive ? Icons.auto_stories_rounded : Icons.check_circle_rounded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () async {
          final bookId = loan['bookId'] as int;
          final book = await _db.getBookById(bookId);
          if (book == null || !mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookDetailScreen(
                book: book,
                onRefresh: () {},
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppColors.surfaceLight.withAlpha(90),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      loan['bookTitle'] ?? 'Unknown Book',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: statusColor.withAlpha(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 12, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          loan['status'] as String,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (loan['bookAuthor'] != null) ...[
                    Icon(Icons.person_outline_rounded,
                        size: 12, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(loan['bookAuthor'] as String,
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(width: 16),
                  ],
                  Icon(Icons.category_rounded,
                      size: 12, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(loan['bookCategory'] ?? '-',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _dateChip(Icons.calendar_today_rounded,
                      'Pinjam: ${_formatDate(loan['borrowDate'])}',
                      AppColors.primary),
                  const SizedBox(width: 8),
                  _dateChip(Icons.event_rounded,
                      'Jatuh tempo: ${_formatDate(loan['dueDate'])}',
                      AppColors.warning),
                ],
              ),
              if (loan['returnDate'] != null) ...[
                const SizedBox(height: 6),
                _dateChip(
                    Icons.check_circle_rounded,
                    'Dikembalikan: ${_formatDate(loan['returnDate'])}',
                    AppColors.success),
              ],
              if (loan['notes'] != null && (loan['notes'] as String).isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.notes_rounded,
                        size: 13, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(loan['notes'] as String,
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ],
          ),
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
          Text(text,
              style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
