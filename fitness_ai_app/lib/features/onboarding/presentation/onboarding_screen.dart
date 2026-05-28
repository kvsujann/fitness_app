import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<_PageData> _pages = const [
    _PageData(
      gradient: AppColors.heroGradient,
      accentGradient: AppColors.orangeGradient,
      emoji: '🏃',
      title: 'Welcome to\nFitAI Coach',
      subtitle: 'Your personal AI fitness trainer\nthat adapts to your lifestyle',
      tag: 'AI-Powered',
    ),
    _PageData(
      gradient: LinearGradient(
        colors: [Color(0xFF1A0E2E), Color(0xFF2D1A4A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      accentGradient: AppColors.purpleGradient,
      emoji: '💪',
      title: 'Smart Workout\nPlans for You',
      subtitle: 'AI creates personalized routines\nbased on your goals & body type',
      tag: 'Personalized',
    ),
    _PageData(
      gradient: LinearGradient(
        colors: [Color(0xFF0A1E1A), Color(0xFF0D2E26)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      accentGradient: AppColors.mintGradient,
      emoji: '📊',
      title: 'Track Your\nProgress Daily',
      subtitle: 'Monitor calories, sleep, water\nand all your health metrics',
      tag: 'Real Data',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Full-screen page view
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (ctx, i) => _buildPage(_pages[i], context),
          ),
          // Bottom controls overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomControls(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(_PageData data, BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      decoration: BoxDecoration(gradient: data.gradient),
      child: Stack(
        children: [
          // Large background orb top-right
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (data.accentGradient)
                        .colors
                        .first
                        .withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Small orb bottom-left
          Positioned(
            bottom: 180,
            left: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (data.accentGradient)
                        .colors
                        .first
                        .withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Decorative small dots
          Positioned(
            top: size.height * 0.25,
            left: 32,
            child: _dot(12, data.accentGradient),
          ),
          Positioned(
            top: size.height * 0.18,
            right: 80,
            child: _dot(8, data.accentGradient),
          ),
          Positioned(
            top: size.height * 0.32,
            right: 40,
            child: _smallSquare(data.accentGradient),
          ),
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tag pill
                  FadeInDown(
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: data.accentGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: (data.accentGradient)
                                .colors
                                .first
                                .withValues(alpha: 0.45),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Text(
                        '✦ ${data.tag}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Emoji illustration
                  FadeInDown(
                    delay: const Duration(milliseconds: 100),
                    child: Center(
                      child: Container(
                        width: (size.width * 0.52).clamp(0.0, 220.0),
                        height: (size.width * 0.52).clamp(0.0, 220.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              (data.accentGradient)
                                  .colors
                                  .first
                                  .withValues(alpha: 0.2),
                              Colors.transparent,
                            ],
                          ),
                          border: Border.all(
                            color: (data.accentGradient)
                                .colors
                                .first
                                .withValues(alpha: 0.25),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            data.emoji,
                            style: const TextStyle(fontSize: 90),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 44),
                  // Title
                  FadeInLeft(
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      data.title,
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Subtitle
                  FadeInLeft(
                    delay: const Duration(milliseconds: 300),
                    child: Text(
                      data.subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.65),
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ),
        ],
      ),
    );
  }

  Widget _dot(double size, LinearGradient grad) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: grad,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _smallSquare(LinearGradient grad) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        gradient: grad,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildBottomControls(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;
    final accentGrad = _pages[_currentPage].accentGradient;

    return Container(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 48),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.3)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Page indicator
          SmoothPageIndicator(
            controller: _controller,
            count: _pages.length,
            effect: ExpandingDotsEffect(
              activeDotColor: Colors.white,
              dotColor: Colors.white.withValues(alpha: 0.3),
              dotHeight: 8,
              dotWidth: 8,
              expansionFactor: 3,
            ),
          ),
          const SizedBox(height: 28),
          // Button
          isLast
              ? _buildStartButton(context, accentGrad)
              : _buildNextButton(accentGrad),
        ],
      ),
    );
  }

  Widget _buildNextButton(LinearGradient grad) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => context.go('/home'),
          child: Text(
            'Skip',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.5),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => _controller.nextPage(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubic,
          ),
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              gradient: grad,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: grad.colors.first.withValues(alpha: 0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.arrow_forward_rounded,
                color: Colors.white, size: 28),
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton(BuildContext context, LinearGradient grad) {
    return BounceInUp(
      child: GestureDetector(
        onTap: () => context.go('/home'),
        child: Container(
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            gradient: grad,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: grad.colors.first.withValues(alpha: 0.5),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Let's Get Started!",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageData {
  final LinearGradient gradient;
  final LinearGradient accentGradient;
  final String emoji;
  final String title;
  final String subtitle;
  final String tag;

  const _PageData({
    required this.gradient,
    required this.accentGradient,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.tag,
  });
}
