import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/animated_icon.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _scanAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.0, 0.6, curve: Cubic(0.16, 1.0, 0.3, 1.0)),
      ),
    );
    _scanAnim = Tween<double>(begin: -0.5, end: 1.5).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.2, 0.9, curve: Curves.easeInOut),
      ),
    );
    _animCtrl.forward();
    _timer = Timer(const Duration(milliseconds: 3200), _navigateToMain);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animCtrl.dispose();
    super.dispose();
  }

  void _navigateToMain() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, _, _) => const LoginScreen(),
          transitionsBuilder: (_, anim, _, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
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
        child: AnimatedBuilder(
          animation: _animCtrl,
          builder: (_, _) {
            return Stack(
              children: [
                Positioned(
                  top: _scanAnim.value * 400 - 2,
                  left: 0,
                  right: 0,
                  height: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          cs.tertiary.withAlpha(200),
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cs.tertiary.withAlpha(80),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Opacity(
                    opacity: _fadeAnim.value,
                    child: Transform.scale(
                      scale: _scaleAnim.value,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: cs.secondary.withAlpha(120),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: cs.secondary.withAlpha(40),
                                  blurRadius: 60,
                                  spreadRadius: 8,
                                ),
                              ],
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: cs.tertiary.withAlpha(25),
                                border: Border.all(
                                  color: AppColors.glassBorder,
                                  width: 1,
                                ),
                              ),
                              child: PulsingIcon(
                                icon: Icons.auto_stories_rounded,
                                size: 48,
                                color: cs.tertiary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [
                                cs.onSurface,
                                cs.secondary,
                                cs.onSurface,
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ).createShader(bounds),
                            child: Text(
                              'PERPUSTAKAAN\nDIGITAL',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 4,
                                height: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: cs.secondary.withAlpha(60),
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'SISTEM INFORMASI',
                              style: TextStyle(
                                fontSize: 10,
                                color: cs.secondary.withAlpha(200),
                                letterSpacing: 6,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 80),
                          SizedBox(
                            width: 100,
                            height: 2,
                            child: LinearProgressIndicator(
                              backgroundColor: AppColors.glassBorder,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(cs.tertiary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
