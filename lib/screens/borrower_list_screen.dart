import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';
import 'borrower_form_screen.dart';
import 'borrower_portal_screen.dart';

class BorrowerListScreen extends StatefulWidget {
  const BorrowerListScreen({super.key});

  @override
  State<BorrowerListScreen> createState() => _BorrowerListScreenState();
}

class _BorrowerListScreenState extends State<BorrowerListScreen> {
  final _db = DatabaseHelper.instance;
  final _searchCtrl = TextEditingController();
  List<Borrower> _borrowers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final query = _searchCtrl.text.trim();
    final data = query.isEmpty
        ? await _db.getBorrowers()
        : await _db.searchBorrowers(query);
    setState(() {
      _borrowers = data;
      _loading = false;
    });
  }

  Future<void> _delete(Borrower b) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.glassBorder),
        ),
        title: const Text('Hapus Peminjam',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Apakah kamu yakin ingin menghapus "${b.name}"?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _db.deleteBorrower(b.id!);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peminjam'),
        centerTitle: true,
      ),
      body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Cari peminjam...',
                  hintStyle:
                      TextStyle(color: AppColors.textMuted),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: AppColors.primary),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              color: Colors.white54),
                          onPressed: () {
                            _searchCtrl.clear();
                            _loadData();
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
                onChanged: (_) => _loadData(),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _borrowers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.people_outline_rounded,
                                  size: 64,
                                  color: AppColors.textMuted),
                              const SizedBox(height: 16),
                              Text(
                                _searchCtrl.text.isEmpty
                                    ? 'Belum ada peminjam'
                                    : 'Peminjam tidak ditemukan',
                                style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 16),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                                16, 8, 16, 100),
                            itemCount: _borrowers.length,
                                            itemBuilder: (_, i) =>
                                _BorrowerCard(
                              borrower: _borrowers[i],
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BorrowerPortalScreen(
                                        borrower: _borrowers[i]),
                                  ),
                                );
                                _loadData();
                              },
                              onDelete: () =>
                                  _delete(_borrowers[i]),
                              onApprove: _borrowers[i].disetujui
                                  ? null
                                  : () async {
                                      await _db.approveBorrower(_borrowers[i].id!);
                                      _loadData();
                                    },
                              onReject: _borrowers[i].disetujui
                                  ? () async {
                                      await _db.rejectBorrower(_borrowers[i].id!);
                                      _loadData();
                                    }
                                  : null,
                            ),
                          ),
            )),
          ],
        ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const BorrowerFormScreen()),
          );
          _loadData();
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}

class _BorrowerCard extends StatelessWidget {
  final Borrower borrower;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const _BorrowerCard({
    required this.borrower,
    required this.onTap,
    required this.onDelete,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final initial = borrower.name.isNotEmpty
        ? borrower.name[0].toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppColors.surfaceLight.withAlpha(90),
            border: Border.all(
                color: borrower.disetujui
                    ? AppColors.success.withAlpha(30)
                    : AppColors.warning.withAlpha(30)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary.withAlpha(30),
                child: Text(
                  initial,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            borrower.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: borrower.disetujui
                                ? AppColors.success.withAlpha(25)
                                : AppColors.warning.withAlpha(25),
                          ),
                          child: Text(
                            borrower.disetujui ? 'Aktif' : 'Pending',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: borrower.disetujui
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.phone_rounded,
                            size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 5),
                        Text(
                          borrower.phone,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onApprove != null)
                IconButton(
                  icon: Icon(Icons.check_circle_outline_rounded,
                      color: AppColors.success, size: 22),
                  tooltip: 'Setujui',
                  onPressed: onApprove,
                ),
              if (onReject != null)
                IconButton(
                  icon: Icon(Icons.cancel_outlined,
                      color: AppColors.error.withAlpha(200), size: 22),
                  tooltip: 'Tolak',
                  onPressed: onReject,
                ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded,
                    color: AppColors.error.withAlpha(200), size: 20),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
