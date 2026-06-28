import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../theme/app_curves.dart';
import '../widgets/glass_container.dart';
import '../widgets/hover_widget.dart';
import 'login_screen.dart';
import 'profile_form_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await DatabaseHelper.instance.getUser();
      if (mounted) {
        setState(() => _user = user);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat profil: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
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
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROFIL',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: 3,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            cs.secondary.withAlpha(30),
                            cs.secondary.withAlpha(10),
                          ],
                        ),
                        border: Border.all(
                          color: cs.secondary.withAlpha(60),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.settings_outlined,
                        color: cs.secondary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                GlassCard(
                  padding: const EdgeInsets.all(24),
                  accentColor: cs.secondary,
                  child: Column(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: cs.secondary.withAlpha(80),
                            width: 1.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: Image.asset(
                            'assets/images/foto_ktm.png',
                            width: 82,
                            height: 82,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.glassBg,
                              ),
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: AppColors.textMuted,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _user?.username ?? 'admin',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'NIM: ${_user?.nim ?? '25343434734'}',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          color: cs.secondary.withAlpha(20),
                          border: Border.all(
                            color: cs.secondary.withAlpha(40),
                          ),
                        ),
                        child: Text(
                          _user?.programStudi ?? 'Sistem Informasi',
                          style: TextStyle(
                            color: cs.secondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                Text(
                  'DOKUMEN IDENTITAS',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                GlassContainer(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kartu Tanda Mahasiswa',
                        style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        child: Image.asset(
                          'assets/images/foto_ktm.png',
                          height: 400,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            height: 400,
                            color: AppColors.glassBg,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.image_outlined,
                                      color: AppColors.textMuted, size: 32),
                                  const SizedBox(height: 6),
                                  Text('Foto KTM',
                                      style: TextStyle(
                                          color: AppColors.textMuted)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(child: _logotCard('assets/images/logo_kampus.png', 'Logo Kampus', cs)),
                    const SizedBox(width: 10),
                    Expanded(child: _logotCard('assets/images/logo_prodi.png', 'Logo Prodi SI', cs)),
                  ],
                ),
                const SizedBox(height: 32),

                Text(
                  'TENTANG APLIKASI',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                GlassContainer(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: cs.tertiary.withAlpha(20),
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusSm),
                            ),
                            child: Icon(
                              Icons.info_outline_rounded,
                              color: cs.tertiary,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Perpustakaan Digital',
                            style: TextStyle(
                              color: cs.onSurface,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Aplikasi Perpustakaan Digital ini dikembangkan untuk '
                        'memudahkan pengelolaan koleksi buku secara digital. '
                        'Dilengkapi dengan fitur CRUD, pencarian, dan kategorisasi buku.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.code_rounded,
                              size: 12, color: cs.primary.withAlpha(150)),
                          const SizedBox(width: 4),
                          Text(
                            'Flutter · SQLite',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 11),
                          ),
                          const Spacer(),
                          Icon(Icons.star_rounded,
                              size: 12, color: AppColors.teal),
                          const SizedBox(width: 3),
                          Text(
                            'v1.0.0',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: HoverWidget(
                    scaleEnd: 1.02,
                    glowOpacity: 0.1,
                    glowColor: cs.secondary,
                    onTap: () async {
                      final result = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProfileFormScreen(user: _user ?? User(
                                username: 'admin',
                                password: 'admin',
                                nim: '25343434734',
                              )),
                        ),
                      );
                      if (result == true && mounted) _loadUser();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                        gradient: LinearGradient(
                          colors: [
                            cs.secondary.withAlpha(25),
                            cs.secondary.withAlpha(10),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: cs.secondary.withAlpha(50),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit_rounded,
                              color: cs.secondary, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'EDIT PROFIL',
                            style: TextStyle(
                              color: cs.secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: HoverWidget(
                    scaleEnd: 1.02,
                    glowOpacity: 0.1,
                    glowColor: AppColors.error,
                    child: OutlinedButton.icon(
                      onPressed: () => _logout(context),
                      icon: const Icon(Icons.logout_rounded, size: 16),
                      label: const Text(
                        'LOGOUT',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(color: AppColors.error.withAlpha(60)),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
    );
  }

  Widget _logotCard(String asset, String label, ColorScheme cs) {
    return GlassContainer(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            child: Image.asset(
              asset,
              height: 64,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Container(
                height: 64,
                color: AppColors.glassBg,
                child: Center(
                  child: Icon(Icons.image_outlined,
                      color: AppColors.textMuted, size: 28),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: cs.primary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, _, _) => const LoginScreen(),
                  transitionsBuilder: (_, anim, _, child) =>
                      FadeTransition(opacity: anim, child: child),
                  transitionDuration: AppCurves.durationNormal,
                ),
                (route) => false,
              );
            },
            child: const Text('Logout',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
