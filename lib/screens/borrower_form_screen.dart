import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_text_field.dart';

class BorrowerFormScreen extends StatefulWidget {
  final Borrower? borrower;

  const BorrowerFormScreen({super.key, this.borrower});

  @override
  State<BorrowerFormScreen> createState() => _BorrowerFormScreenState();
}

class _BorrowerFormScreenState extends State<BorrowerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _loading = false;

  bool get _isEditing => widget.borrower != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final b = widget.borrower!;
      _nameCtrl.text = b.name;
      _phoneCtrl.text = b.phone;
      _emailCtrl.text = b.email ?? '';
      _addressCtrl.text = b.address ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final borrower = Borrower(
      id: widget.borrower?.id,
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty
          ? null
          : _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty
          ? null
          : _addressCtrl.text.trim(),
    );

    final db = DatabaseHelper.instance;
    if (_isEditing) {
      await db.updateBorrower(borrower);
    } else {
      await db.insertBorrower(borrower);
    }

    if (!mounted) return;
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Text(_isEditing
                ? 'Peminjam berhasil diperbarui'
                : 'Peminjam berhasil ditambahkan'),
          ],
        ),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Peminjam' : 'Tambah Peminjam'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassTextField(
                  controller: _nameCtrl,
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama peminjam',
                  icon: Icons.person_rounded,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 16),
                GlassTextField(
                  controller: _phoneCtrl,
                  label: 'No. Handphone',
                  hint: '08xxxxxxxxxx',
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'No. HP tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 16),
                GlassTextField(
                  controller: _emailCtrl,
                  label: 'Email (opsional)',
                  hint: 'contoh@email.com',
                  icon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: null,
                ),
                const SizedBox(height: 16),
                GlassTextField(
                  controller: _addressCtrl,
                  label: 'Alamat (opsional)',
                  hint: 'Masukkan alamat',
                  icon: Icons.location_on_rounded,
                  maxLines: 3,
                  validator: null,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEditing
                                ? 'Perbarui Peminjam'
                                : 'Simpan Peminjam',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
    );
  }
}
