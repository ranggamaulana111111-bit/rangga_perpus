import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../screens/login_screen.dart';
import '../screens/book_form_screen.dart';
import '../screens/borrower_list_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/report_screen.dart';
import '../screens/confirm_loans_screen.dart';

class AppDrawer extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;

  const AppDrawer({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.bgDark,
              Color(0xFF11161E),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(child: _buildMenu(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.glassBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.primary.withAlpha(60),
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'PERPUSTAKAAN\nDIGITAL',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: 2,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'SISTEM INFORMASI',
            style: TextStyle(
              fontSize: 9,
              color: AppColors.primary.withAlpha(200),
              letterSpacing: 3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenu(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _MenuItem(
          icon: Icons.grid_view_rounded,
          label: 'Beranda',
          selected: currentIndex == 0,
          onTap: () => _select(context, 0),
        ),
        _MenuItem(
          icon: Icons.auto_stories_rounded,
          label: 'Koleksi Buku',
          selected: currentIndex == 1,
          onTap: () => _select(context, 1),
        ),
        _MenuItem(
          icon: Icons.add_rounded,
          label: 'Tambah Buku',
          selected: false,
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const BookFormScreen()),
            );
          },
        ),
        _MenuItem(
          icon: Icons.people_outline_rounded,
          label: 'Peminjam',
          selected: false,
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const BorrowerListScreen()),
            );
          },
        ),
        _MenuItem(
          icon: Icons.verified_user_rounded,
          label: 'Konfirmasi',
          selected: false,
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const ConfirmLoansScreen()),
            );
          },
        ),
        _MenuItem(
          icon: Icons.bar_chart_rounded,
          label: 'Grafik',
          selected: false,
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            );
          },
        ),
        _MenuItem(
          icon: Icons.assignment_rounded,
          label: 'Laporan',
          selected: false,
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportScreen()),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Divider(height: 1, color: AppColors.glassBorder),
        ),
        _MenuItem(
          icon: Icons.person_outline_rounded,
          label: 'Profil',
          selected: currentIndex == 2,
          onTap: () => _select(context, 2),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Divider(height: 1, color: AppColors.glassBorder),
        ),
        _MenuItem(
          icon: Icons.logout_rounded,
          label: 'Logout',
          selected: false,
          isDestructive: true,
          onTap: () => _logout(context),
        ),
      ],
    );
  }

  void _select(BuildContext context, int index) {
    Navigator.pop(context);
    if (index != currentIndex) onItemSelected(index);
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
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
                  transitionDuration: const Duration(milliseconds: 300),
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

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? AppColors.error
        : AppColors.primary;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        gradient: selected
            ? LinearGradient(
                colors: [
                  AppColors.primary.withAlpha(20),
                  AppColors.primary.withAlpha(8),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null,
        border: selected
            ? Border.all(color: AppColors.primary.withAlpha(30))
            : null,
      ),
      child: ListTile(
        dense: true,
        leading: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: selected
                ? color.withAlpha(20)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            icon,
            color: selected
                ? color
                : color.withAlpha(160),
            size: 18,
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            color: selected
                ? AppColors.textPrimary
                : AppColors.textSecondary,
            fontWeight:
                selected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
            letterSpacing: 0.3,
          ),
        ),
        trailing: selected
            ? Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        onTap: onTap,
      ),
    );
  }
}
