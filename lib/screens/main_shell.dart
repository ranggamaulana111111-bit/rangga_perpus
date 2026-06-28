import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../theme/app_curves.dart';
import '../widgets/app_drawer.dart';
import '../widgets/animated_icon.dart';
import '../widgets/ambient_background.dart';
import '../widgets/hover_widget.dart';
import 'home_screen.dart';
import 'book_list_screen.dart';
import 'book_form_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _navCtrl;
  late Animation<double> _navAnim;

  @override
  void initState() {
    super.initState();
    _navCtrl = AnimationController(
      vsync: this,
      duration: AppCurves.durationSlow,
    )..forward();
    _navAnim = CurvedAnimation(
      parent: _navCtrl,
      curve: AppCurves.premiumSpring,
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
    final cs = Theme.of(context).colorScheme;
    final pages = <Widget>[
      HomeScreen(
        onNavigateToKoleksi: () => switchToTab(1),
        onNavigateToProfil: () => switchToTab(2),
      ),
      BookListScreen(
        onNavigateToProfile: () => switchToTab(2),
      ),
      const ProfileScreen(),
    ];

    return Stack(
      children: [
        // Immersive animated background — isolated behind RepaintBoundary.
        // This runs continuously at low opacity; it never rebuilds foreground UI.
        const Positioned.fill(
          child: RepaintBoundary(
            child: AmbientBackground(),
          ),
        ),

        // Foreground UI — glassmorphic cards provide the readability guard
        // via BackdropFilter blur.
          Scaffold(
            extendBody: true,
            backgroundColor: Colors.transparent,
            drawer: AppDrawer(
              currentIndex: _currentIndex,
              onItemSelected: (i) => switchToTab(i),
            ),
            floatingActionButton: _currentIndex == 1
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 56),
                    child: HoverWidget(
                      scaleEnd: 1.06,
                      glowOpacity: 0.2,
                      glowColor: cs.secondary,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookFormScreen(),
                        ),
                      ).then((_) => setState(() {})),
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              cs.secondary,
                              cs.secondary.withAlpha(200),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: cs.secondary.withAlpha(80),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  )
                : null,
            body: AnimatedSwitcher(
            duration: AppCurves.durationNormal,
            switchInCurve: AppCurves.premiumSpring,
            switchOutCurve: AppCurves.premiumSpring,
            child: pages[_currentIndex],
          ),
          bottomNavigationBar: AnimatedBuilder(
            animation: _navAnim,
            builder: (_, _) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - _navAnim.value)),
                child: Opacity(
                  opacity: _navAnim.value.clamp(0.0, 1.0),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.bgSurface.withAlpha(230),
                          AppColors.bgSurfaceLight.withAlpha(200),
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.glassBorder,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cs.tertiary.withAlpha(15),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Colors.black.withAlpha(100),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      child: BottomNavigationBar(
                        currentIndex: _currentIndex,
                        onTap: switchToTab,
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        selectedItemColor: cs.secondary,
                        unselectedItemColor: AppColors.textMuted,
                        type: BottomNavigationBarType.fixed,
                        selectedLabelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                          letterSpacing: 1.0,
                          color: cs.secondary,
                        ),
                        unselectedLabelStyle: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                        items: [
                          _navItem(Icons.grid_view_rounded, 'Beranda', 0, cs),
                          _navItem(Icons.auto_stories_rounded, 'Koleksi', 1, cs),
                          _navItem(Icons.person_outline_rounded, 'Profil', 2, cs),
                        ],
                      ),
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

  BottomNavigationBarItem _navItem(IconData icon, String label, int index, ColorScheme cs) {
    final active = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: AppCurves.durationNormal,
        curve: AppCurves.premiumSpring,
        padding: EdgeInsets.all(active ? 8 : 6),
        decoration: BoxDecoration(
          color: active ? cs.secondary.withAlpha(25) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: active
              ? Border.all(color: cs.secondary.withAlpha(40))
              : null,
        ),
        child: AnimatedNavIcon(
          icon: icon,
          isActive: active,
          size: active ? 20 : 18,
          activeColor: cs.secondary,
        ),
      ),
      activeIcon: AnimatedContainer(
        duration: AppCurves.durationNormal,
        curve: AppCurves.premiumSpring,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cs.secondary,
              cs.secondary.withAlpha(200),
            ],
          ),
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          boxShadow: [
            BoxShadow(
              color: cs.secondary.withAlpha(80),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AnimatedNavIcon(
          icon: icon,
          isActive: true,
          size: 18,
          activeColor: cs.onSecondary,
        ),
      ),
      label: label,
    );
  }
}
