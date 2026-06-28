import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/glass_container.dart';
import '../widgets/hover_widget.dart';

class ProfileFormScreen extends StatefulWidget {
  final User user;
  const ProfileFormScreen({super.key, required this.user});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _usernameCtrl;
  late TextEditingController _nimCtrl;
  late TextEditingController _prodiCtrl;
  late TextEditingController _passwordCtrl;
  late TextEditingController _newPasswordCtrl;
  bool _loading = false;
  bool _changePassword = false;

  @override
  void initState() {
    super.initState();
    _usernameCtrl = TextEditingController(text: widget.user.username);
    _nimCtrl = TextEditingController(text: widget.user.nim);
    _prodiCtrl = TextEditingController(text: widget.user.programStudi);
    _passwordCtrl = TextEditingController();
    _newPasswordCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _nimCtrl.dispose();
    _prodiCtrl.dispose();
    _passwordCtrl.dispose();
    _newPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final db = DatabaseHelper.instance;

      if (_changePassword) {
        final loginOk = await db.login(
          widget.user.username,
          _passwordCtrl.text,
        );
        if (!mounted) return;
        if (!loginOk) {
          setState(() => _loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password saat ini salah'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        await db.updatePassword(_newPasswordCtrl.text);
      }

      final updated = widget.user.copyWith(
        username: _usernameCtrl.text.trim(),
        nim: _nimCtrl.text.trim(),
        programStudi: _prodiCtrl.text.trim(),
      );
      await db.updateUser(updated);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 18),
              SizedBox(width: 12),
              Text('Profil berhasil diperbarui'),
            ],
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Edit Profil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassContainer(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DATA AKUN',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _glassField(
                      label: 'Username',
                      controller: _usernameCtrl,
                      icon: Icons.person_outline_rounded,
                      validator: (v) =>
                          v?.trim().isEmpty == true ? 'Tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 16),
                    _glassField(
                      label: 'NIM',
                      controller: _nimCtrl,
                      icon: Icons.badge_rounded,
                      validator: (v) =>
                          v?.trim().isEmpty == true ? 'Tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 16),
                    _glassField(
                      label: 'Program Studi',
                      controller: _prodiCtrl,
                      icon: Icons.school_rounded,
                      validator: (v) =>
                          v?.trim().isEmpty == true ? 'Tidak boleh kosong' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GlassContainer(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'UBAH PASSWORD',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.5,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => setState(() => _changePassword = !_changePassword),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                              color: cs.secondary.withAlpha(20),
                              border: Border.all(color: cs.secondary.withAlpha(40)),
                            ),
                            child: Text(
                              _changePassword ? 'Batal' : 'Ubah',
                              style: TextStyle(
                                color: cs.secondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_changePassword) ...[
                      const SizedBox(height: 20),
                      _glassField(
                        label: 'Password Saat Ini',
                        controller: _passwordCtrl,
                        icon: Icons.lock_outline_rounded,
                        obscure: true,
                        validator: (v) =>
                            v?.isEmpty == true ? 'Masukkan password saat ini' : null,
                      ),
                      const SizedBox(height: 16),
                      _glassField(
                        label: 'Password Baru',
                        controller: _newPasswordCtrl,
                        icon: Icons.lock_rounded,
                        obscure: true,
                        validator: (v) =>
                            v != null && v.length < 3 ? 'Minimal 3 karakter' : null,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: HoverWidget(
                  scaleEnd: 1.02,
                  glowOpacity: 0.15,
                  glowColor: cs.secondary,
                  onTap: _loading ? null : _save,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      gradient: LinearGradient(
                        colors: [cs.secondary, cs.secondary.withAlpha(200)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cs.secondary.withAlpha(60),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.save_rounded,
                                    color: Colors.white, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'SIMPAN PERUBAHAN',
                                  style: TextStyle(
                                    color: cs.onSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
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

  Widget _glassField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        color: AppColors.glassBg,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          letterSpacing: 0.3,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
          prefixIcon: Icon(icon, color: AppColors.textMuted, size: 18),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
