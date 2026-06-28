import 'dart:io' show File;
import 'dart:typed_data' show Uint8List;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart' show Share, XFile;
import 'package:path_provider/path_provider.dart';
import '../database/database_helper.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';
import '../widgets/hover_widget.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _loans = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _loading = true;

  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (mounted) setState(() => _loading = true);
    try {
      final data = await _db.getLoansWithDetails();
      if (!mounted) return;
      setState(() {
        _loans = data;
        _filtered = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat laporan: $e')),
      );
    }
  }

  void _applyFilter() {
    setState(() {
      _filtered = _loans.where((l) {
        try {
          if (_startDate != null) {
            final d = DateTime.parse(l['borrowDate'] as String);
            if (d.isBefore(_startDate!)) return false;
          }
          if (_endDate != null) {
            final d = DateTime.parse(l['borrowDate'] as String);
            if (d.isAfter(_endDate!.add(const Duration(days: 1)))) return false;
          }
        } catch (_) {}
        return true;
      }).toList();
    });
  }

  Future<void> _pickStartDate() async {
    final cs = Theme.of(context).colorScheme;
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (_, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: cs.secondary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
      _applyFilter();
    }
  }

  Future<void> _pickEndDate() async {
    final cs = Theme.of(context).colorScheme;
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (_, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: cs.secondary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
      _applyFilter();
    }
  }

  Future<void> _exportCsv() async {
    if (_filtered.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tidak ada data untuk diexport'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final header = [
      'Judul Buku',
      'Penulis',
      'Peminjam',
      'No. Telepon',
      'Tgl Pinjam',
      'Jatuh Tempo',
      'Tgl Kembali',
      'Status',
      'Catatan',
    ];

    final rows = _filtered.map((l) {
      return [
        l['bookTitle'] ?? '-',
        l['bookAuthor'] ?? '-',
        l['borrowerName'] ?? '-',
        l['borrowerPhone'] ?? '-',
        _fmtDate(l['borrowDate']),
        _fmtDate(l['dueDate']),
        l['returnDate'] != null ? _fmtDate(l['returnDate']) : '-',
        l['status'] ?? '-',
        l['notes'] ?? '-',
      ];
    }).toList();

    final csvData = [header, ...rows];
    final csvStr = const ListToCsvConverter().convert(csvData);

    if (kIsWeb) {
      await Share.shareXFiles(
        [XFile.fromData(Uint8List.fromList(csvStr.codeUnits),
            name:
                'laporan_peminjaman_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv',
            mimeType: 'text/csv')],
        text: 'Laporan Peminjaman Perpustakaan Digital',
      );
    } else {
      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/laporan_peminjaman_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv');
      await file.writeAsString(csvStr);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Laporan Peminjaman Perpustakaan Digital',
      );
    }
  }

  String _fmtDate(String iso) {
    try {
      return DateFormat('dd/MM/yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  _header(cs),
                  _filterBar(cs),
                  const SizedBox(height: 4),
                  Expanded(
                    child: _filtered.isEmpty
                        ? _emptyState(cs)
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                                24, 8, 24, 100),
                            itemCount: _filtered.length,
                            itemBuilder: (_, i) =>
                                _loanCard(_filtered[i], cs),
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _header(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 24, 8),
      child: Row(
        children: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.glassBg,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 18,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LAPORAN',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: 3,
                  ),
                ),
                Text(
                  '${_filtered.length} data peminjaman',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          HoverWidget(
            scaleEnd: 1.05,
            glowOpacity: 0.1,
            glowColor: cs.secondary,
            onTap: _exportCsv,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.secondary.withAlpha(20),
                border: Border.all(
                    color: cs.secondary.withAlpha(50)),
              ),
              child: Icon(
                Icons.file_download_rounded,
                color: cs.secondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterBar(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _pickStartDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: AppColors.glassBg,
                  border:
                      Border.all(color: AppColors.glassBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 14, color: cs.secondary),
                    const SizedBox(width: 6),
                    Text(
                      _startDate != null
                          ? DateFormat('dd/MM/yyyy')
                              .format(_startDate!)
                          : 'Dari',
                      style: TextStyle(
                        color: _startDate != null
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    if (_startDate != null) ...[
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          setState(() => _startDate = null);
                          _applyFilter();
                        },
                        child: const Icon(Icons.close_rounded,
                            size: 14,
                            color: AppColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: _pickEndDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: AppColors.glassBg,
                  border:
                      Border.all(color: AppColors.glassBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.event_rounded,
                        size: 14, color: cs.secondary),
                    const SizedBox(width: 6),
                    Text(
                      _endDate != null
                          ? DateFormat('dd/MM/yyyy')
                              .format(_endDate!)
                          : 'Sampai',
                      style: TextStyle(
                        color: _endDate != null
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    if (_endDate != null) ...[
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          setState(() => _endDate = null);
                          _applyFilter();
                        },
                        child: const Icon(Icons.close_rounded,
                            size: 14,
                            color: AppColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loanCard(Map<String, dynamic> loan, ColorScheme cs) {
    final isActive = loan['status'] == 'Dipinjam';
    final stColor = isActive ? cs.secondary : AppColors.textMuted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassContainer(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    loan['bookTitle'] ?? '-',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: stColor.withAlpha(20),
                    border: Border.all(
                        color: stColor.withAlpha(40)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive
                            ? Icons.hourglass_top_rounded
                            : Icons.check_circle_rounded,
                        size: 12,
                        color: stColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        loan['status'] as String,
                        style: TextStyle(
                          color: stColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.person_rounded,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(loan['borrowerName'] ?? '-',
                    style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12)),
                const SizedBox(width: 16),
                Icon(Icons.phone_rounded,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(loan['borrowerPhone'] ?? '-',
                    style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _dateBadge(
                    Icons.calendar_today_rounded,
                    'Pinjam: ${_fmtDate(loan['borrowDate'])}',
                    cs.secondary),
                const SizedBox(width: 8),
                _dateBadge(
                    Icons.event_rounded,
                    'Jatuh tempo: ${_fmtDate(loan['dueDate'])}',
                    AppColors.warning),
              ],
            ),
            if (loan['returnDate'] != null) ...[
              const SizedBox(height: 8),
              _dateBadge(
                  Icons.check_circle_rounded,
                  'Kembali: ${_fmtDate(loan['returnDate'])}',
                  AppColors.success),
            ],
          ],
        ),
      ),
    );
  }

  Widget _dateBadge(
      IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withAlpha(15),
        border: Border.all(color: color.withAlpha(30)),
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

  Widget _emptyState(ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cs.secondary.withAlpha(15),
              border: Border.all(
                  color: cs.secondary.withAlpha(30)),
            ),
            child: Icon(
              Icons.inbox_rounded,
              size: 44,
              color: cs.secondary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Belum ada data peminjaman',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tidak ada laporan untuk ditampilkan',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
