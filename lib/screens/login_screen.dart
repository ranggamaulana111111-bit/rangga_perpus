import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/glass_container.dart';
import '../widgets/hover_widget.dart';
import '../widgets/page_transition.dart';
import 'main_shell.dart';
import 'borrower_main_shell.dart';
import 'borrower_register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _obscurePassword = true;
  bool _isAdminMode = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final db = DatabaseHelper.instance;

    if (_isAdminMode) {
      try {
        final success = await db.login(
          _usernameController.text.trim(),
          _passwordController.text,
        );
        if (!mounted) return;
        setState(() => _loading = false);
        if (success) {
          Navigator.pushReplacement(context, premiumReplace(const MainShell()));
        } else {
          _showMessage('Login Gagal', 'Username atau password salah.', false);
        }
      } catch (e) {
        if (!mounted) return;
        setState(() => _loading = false);
        _showMessage('Error', 'Terjadi kesalahan: $e', false);
      }
    } else {
      try {
        final borrower =
            await db.getBorrowerByPhone(_phoneController.text.trim());
        if (!mounted) return;
        setState(() => _loading = false);
        if (borrower != null) {
          Navigator.pushReplacement(
            context,
            premiumReplace(BorrowerMainShell(borrower: borrower)),
          );
        } else {
          _showMessage('Login Gagal', 'Nomor telepon tidak terdaftar.', false);
        }
      } catch (e) {
        if (!mounted) return;
        setState(() => _loading = false);
        _showMessage('Error', 'Terjadi kesalahan: $e', false);
      }
    }
  }

  void _showMessage(String title, String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              success ? Icons.check_circle : Icons.error,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
        backgroundColor: success ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.bgDark,
              const Color(0xFF11161E),
              AppColors.bgDark,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlassContainer(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: cs.secondary.withAlpha(80),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.auto_stories_rounded,
                              size: 36,
                              color: cs.secondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _isAdminMode ? 'MASUK ADMIN' : 'MASUK PEMINJAM',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                  letterSpacing: 2,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Silakan login untuk melanjutkan',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  letterSpacing: 0.5,
                                ),
                          ),
                          const SizedBox(height: 24),

                          // Role toggle
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusMd),
                              color: AppColors.glassBg,
                              border: Border.all(color: AppColors.glassBorder),
                            ),
                            child: Row(
                              children: [
                                _roleTab(
                                    'Admin', Icons.admin_panel_settings_rounded, true, cs),
                                _roleTab(
                                    'Peminjam', Icons.people_rounded, false, cs),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          if (_isAdminMode) ...[
                            _glassInput(
                              controller: _usernameController,
                              hint: 'Username (Nama Mahasiswa)',
                              icon: Icons.person_outline_rounded,
                              accent: cs.secondary,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Username tidak boleh kosong'
                                  : null,
                            ),
                            const SizedBox(height: AppSizes.spaceMd),
                            _glassInput(
                              controller: _passwordController,
                              hint: 'Password (NIM)',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              accent: cs.secondary,
                              suffix: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded,
                                  color: AppColors.textMuted,
                                  size: 18,
                                ),
                                onPressed: () =>
                                    setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Password tidak boleh kosong'
                                  : null,
                            ),
                          ] else ...[
                            _glassInput(
                              controller: _phoneController,
                              hint: 'Nomor Telepon',
                              icon: Icons.phone_outlined,
                              accent: cs.secondary,
                              keyboardType: TextInputType.phone,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Nomor telepon tidak boleh kosong'
                                  : null,
                            ),
                            const SizedBox(height: AppSizes.spaceMd),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusMd),
                                color: cs.secondary.withAlpha(8),
                                border: Border.all(
                                  color: cs.secondary.withAlpha(25),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline_rounded,
                                      size: 14, color: cs.secondary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Masukkan nomor telepon yang terdaftar '
                                      'untuk melihat portal peminjaman Anda.',
                                      style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: HoverWidget(
                              scaleEnd: 1.02,
                              glowOpacity: 0.15,
                              glowColor: cs.secondary,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: cs.primary,
                                  foregroundColor: cs.onPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(AppSizes.radiusMd),
                                  ),
                                  elevation: 0,
                                ),
                                child: _loading
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: cs.onPrimary,
                                        ),
                                      )
                                    : Text(
                                        _isAdminMode ? 'LOGIN' : 'MASUK',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 2,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_isAdminMode) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BorrowerRegisterScreen(),
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: cs.tertiary,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusMd),
                            ),
                          ),
                          child: Text(
                            'Belum punya akun? Daftar di sini',
                            style:
                                TextStyle(fontSize: 12, letterSpacing: 0.3),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleTab(String label, IconData icon, bool isAdmin, ColorScheme cs) {
    final active = _isAdminMode == isAdmin;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isAdminMode = isAdmin),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: const Cubic(0.16, 1.0, 0.3, 1.0),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            color: active ? cs.secondary.withAlpha(25) : Colors.transparent,
            border: active
                ? Border.all(color: cs.secondary.withAlpha(50))
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 14,
                  color: active ? cs.secondary : AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: active ? cs.secondary : AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color accent,
    bool obscureText = false,
    Widget? suffix,
    TextInputType? keyboardType,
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
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
          ),
          prefixIcon: Icon(icon, color: accent, size: 18),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        validator: validator,
      ),
    );
  }
}
