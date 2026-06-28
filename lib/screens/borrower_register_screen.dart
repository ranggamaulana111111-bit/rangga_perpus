import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_text_field.dart';
import 'borrower_portal_screen.dart';

class BorrowerRegisterScreen extends StatefulWidget {
  const BorrowerRegisterScreen({super.key});

  @override
  State<BorrowerRegisterScreen> createState() => _BorrowerRegisterScreenState();
}

class _BorrowerRegisterScreenState extends State<BorrowerRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final db = DatabaseHelper.instance;
    final existing = await db.getBorrowerByPhone(_phoneCtrl.text.trim());
    if (existing != null) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Nomor telepon sudah terdaftar')),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final borrower = Borrower(
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );

    try {
      await db.insertBorrower(borrower);
      final saved = await db.getBorrowerByPhone(borrower.phone);
      if (!mounted) return;
      if (saved != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BorrowerPortalScreen(borrower: saved),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('Gagal mendaftar: $e')),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Peminjam'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondary.withAlpha(40),
                      border: Border.all(color: AppColors.secondary.withAlpha(80)),
                    ),
                    child: const Icon(
                      Icons.person_add_rounded,
                      size: 48,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                GlassTextField(
                  controller: _nameCtrl,
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap',
                  icon: Icons.person_rounded,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Nama tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),
                GlassTextField(
                  controller: _phoneCtrl,
                  label: 'Nomor Telepon',
                  hint: 'Masukkan nomor telepon',
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Nomor telepon tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),
                GlassTextField(
                  controller: _emailCtrl,
                  label: 'Email (opsional)',
                  hint: 'Masukkan email',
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
                    onPressed: _loading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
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
                        : const Text(
                            'Daftar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }
}
