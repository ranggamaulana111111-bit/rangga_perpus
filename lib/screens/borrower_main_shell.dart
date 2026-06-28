import 'package:flutter/material.dart';
import '../models/borrower.dart';
import '../theme/app_colors.dart';
import '../widgets/ambient_background.dart';
import 'borrower_home_screen.dart';
import 'borrower_book_list_screen.dart';
import 'my_books_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class BorrowerMainShell extends StatefulWidget {
  final Borrower borrower;

  const BorrowerMainShell({super.key, required this.borrower});

  @override
  State<BorrowerMainShell> createState() => _BorrowerMainShellState();
}

class _BorrowerMainShellState extends State<BorrowerMainShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _navCtrl;
  late Animation<double> _navAnim;

  @override
  void initState() {
    super.initState();
    _navCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _navAnim = CurvedAnimation(
      parent: _navCtrl,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _navCtrl.dispose();
    super.dispose();
  }

  void switchToTab(int index) {
    if (index == _currentIndex) return;
    _navCtrl.forward(from: 0);
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      BorrowerHomeScreen(
        borrower: widget.borrower,
        onNavigateToTab: switchToTab,
      ),
      BorrowerBookListScreen(borrower: widget.borrower),
      MyBooksScreen(borrower: widget.borrower),
      const ProfileScreen(),
    ];

    return Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: AmbientBackground(),
          ),
        ),
        Scaffold(
          extendBody: true,
          backgroundColor: Colors.transparent,
          drawer: _BorrowerDrawer(
            borrower: widget.borrower,
            currentIndex: _currentIndex,
            onItemSelected: (i) => switchToTab(i),
          ),
          body: Column(
        children: [
          if (!widget.borrower.disetujui)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.warning.withAlpha(30),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: AppColors.warning, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Akun Anda belum disetujui admin. Anda belum bisa meminjam atau membaca buku.',
                      style: TextStyle(
                        color: AppColors.warning.withAlpha(220),
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: pages,
            ),
          ),
        ],
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: _navAnim,
        builder: (_, _) {
          return Transform.scale(
            scale: 0.95 + 0.05 * _navAnim.value,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  colors: [
                    AppColors.surface.withAlpha(230),
                    AppColors.surfaceLight.withAlpha(200),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: AppColors.glassBorder),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withAlpha(25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  ...AppColors.cardShadow,
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: switchToTab,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedItemColor: AppColors.secondary,
                  unselectedItemColor: AppColors.textMuted,
                  type: BottomNavigationBarType.fixed,
                  selectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  unselectedLabelStyle: const TextStyle(fontSize: 11),
                  items: [
                    _navItem(Icons.home_rounded, 'Beranda', 0),
                    _navItem(Icons.auto_stories_rounded, 'Koleksi', 1),
                    _navItem(Icons.book_rounded, 'Buku Saya', 2),
                    _navItem(Icons.person_rounded, 'Profil', 3),
                  ],
                ),
              ),
            ),
          );
        },
      ),
        ),
      ],
    );
  }

  BottomNavigationBarItem _navItem(IconData icon, String label, int index) {
    final active = _currentIndex == index;
    final color = AppColors.secondary;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.all(active ? 8 : 6),
        decoration: BoxDecoration(
          color: active ? color.withAlpha(30) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: active ? 24 : 22),
      ),
      activeIcon: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withAlpha(180)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppColors.glow(color, opacity: 0.4),
        ),
        child: Icon(icon, size: 22, color: Colors.white),
      ),
      label: label,
    );
  }
}

class _BorrowerDrawer extends StatelessWidget {
  final Borrower borrower;
  final int currentIndex;
  final ValueChanged<int> onItemSelected;

  const _BorrowerDrawer({
    required this.borrower,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgDark, AppColors.bgMid],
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
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.glassBorder)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.secondary.withAlpha(30),
            child: Text(
              borrower.name.isNotEmpty
                  ? borrower.name[0].toUpperCase()
                  : '?',
              style: TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  borrower.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  borrower.phone,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.secondary.withAlpha(200),
                  ),
                ),
              ],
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
          icon: Icons.home_rounded,
          label: 'Beranda',
          selected: currentIndex == 0,
          color: AppColors.secondary,
          onTap: () {
            Navigator.pop(context);
            if (currentIndex != 0) onItemSelected(0);
          },
        ),
        _MenuItem(
          icon: Icons.auto_stories_rounded,
          label: 'Koleksi',
          selected: currentIndex == 1,
          color: AppColors.secondary,
          onTap: () {
            Navigator.pop(context);
            if (currentIndex != 1) onItemSelected(1);
          },
        ),
        _MenuItem(
          icon: Icons.book_rounded,
          label: 'Buku Saya',
          selected: currentIndex == 2,
          color: AppColors.secondary,
          onTap: () {
            Navigator.pop(context);
            if (currentIndex != 2) onItemSelected(2);
          },
        ),
        _MenuItem(
          icon: Icons.person_rounded,
          label: 'Profil',
          selected: currentIndex == 3,
          color: AppColors.secondary,
          onTap: () {
            Navigator.pop(context);
            if (currentIndex != 3) onItemSelected(3);
          },
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Divider(height: 1),
        ),
        _MenuItem(
          icon: Icons.logout_rounded,
          label: 'Logout',
          selected: false,
          color: AppColors.error,
          onTap: () => _logout(context),
        ),
      ],
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.glassBorder),
        ),
        title: const Text('Logout',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Apakah kamu yakin ingin logout?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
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
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child:
                Text('Logout', style: TextStyle(color: AppColors.error)),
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
  final Color color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: selected
            ? LinearGradient(
                colors: [color.withAlpha(25), color.withAlpha(10)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null,
        border: selected ? Border.all(color: color.withAlpha(25)) : null,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: selected ? color.withAlpha(20) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: selected ? color : color.withAlpha(160),
            size: 22,
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            color: selected
                ? AppColors.textPrimary
                : AppColors.textPrimary.withAlpha(180),
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        trailing: selected
            ? Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withAlpha(180)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : null,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        onTap: onTap,
      ),
    );
  }
}
