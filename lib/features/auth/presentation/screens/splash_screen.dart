import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _scale;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));
    _fade     = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0, 0.4, curve: Curves.easeIn)));
    _scale    = Tween<double>(begin: 0.6, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0, 0.5, curve: Curves.elasticOut)));
    _progress = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.3, 0.9)));
    _ctrl.forward();
    Future.delayed(const Duration(milliseconds: 2400), () {
      // Phase 5: check FirebaseAuth.currentUser → route by role
      Get.offAllNamed(AppRoutes.onboarding);
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Stack(
          children: [
            // Background gradient
            Container(
              decoration: const BoxDecoration(gradient: AppColors.darkBgGradient),
            ),
            // Center logo
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 88, height: 88,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 30, spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.sports_cricket_rounded,
                            color: Colors.white, size: 46),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'YourArena',
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 32,
                          fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Book · Play · Win',
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 14,
                          color: AppColors.darkTextHint, letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Progress bar
            Positioned(
              bottom: 60,
              left: 60, right: 60,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _progress.value,
                      backgroundColor: AppColors.darkBorder,
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      minHeight: 3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pakistan\'s Sports Arena Platform',
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 11,
                      color: AppColors.darkTextHint,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
