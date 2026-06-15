import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  static const _slides = [
    _Slide(
      icon: Icons.search_rounded,
      title: 'Find Your Arena',
      subtitle: 'Browse hundreds of verified sports arenas across Pakistan — cricket, football, badminton and more.',
      gradient: AppColors.primaryGradient,
    ),
    _Slide(
      icon: Icons.flash_on_rounded,
      title: 'Book in Seconds',
      subtitle: 'Pick your date and time slot, pay 40% advance via JazzCash, and your spot is secured instantly.',
      gradient: AppColors.accentGradient,
    ),
    _Slide(
      icon: Icons.emoji_events_rounded,
      title: 'Play Without Hassle',
      subtitle: 'Show your QR code at the gate. No paperwork, no waiting. Just show up and play.',
      gradient: AppColors.primaryGradient,
    ),
  ];

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Skip
            Align(
              alignment: Alignment.topRight,
              child: AnimatedOpacity(
                opacity: _page < 2 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: TextButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.roleSelection),
                  child: const Text('Skip', style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 14,
                    color: AppColors.darkTextHint,
                  )),
                ),
              ),
            ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _slides.length,
                itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
              ),
            ),

            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _page == i ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _page == i ? AppColors.primary : AppColors.darkBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              )),
            ),

            const SizedBox(height: 32),

            // CTA
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AppButton(
                label: _page == 2 ? 'Get Started' : 'Next',
                onTap: () {
                  if (_page < 2) {
                    _ctrl.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
                  } else {
                    Get.offAllNamed(AppRoutes.roleSelection);
                  }
                },
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide({required this.icon, required this.title, required this.subtitle, required this.gradient});
  final IconData icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 140, height: 140,
          decoration: BoxDecoration(
            gradient: slide.gradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 40, spreadRadius: 8,
              ),
            ],
          ),
          child: Icon(slide.icon, size: 64, color: Colors.white),
        ),
        const SizedBox(height: 40),
        Text(
          slide.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 26,
            fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          slide.subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 14, height: 1.6,
            color: AppColors.darkTextSecondary,
          ),
        ),
      ],
    ),
  );
}
