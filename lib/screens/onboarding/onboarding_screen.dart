import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/app_theme.dart';
import '../../widgets/coinmoney_logo.dart';
import '../../widgets/coin_badge.dart';
import '../../widgets/primary_button.dart';
import 'welcome_screen.dart';

/// 3-page Onboarding flow matching Onboarding 1, 2, and 3 Figma screens.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _pageOffset = 0.0; // Tracks the exact page position (0.0, 1.0, 2.0 during swipe)

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      title: 'Take hold of your\nfinances',
      subtitle:
          'Track your portfolio in real time, monitor market movers, and grow your crypto wealth effortlessly.',
      showHeaderLogo: true, // Show Coinmoney logo on page 1
    ),
    _OnboardingSlide(
      title: 'Smart trading tools',
      subtitle:
          'Analyze candlestick trends, technical indicators, and live order books with fast spot execution.',
      showHeaderLogo: true,
    ),
    _OnboardingSlide(
      title: 'Invest in the future',
      subtitle:
          'Buy, sell, exchange, and withdraw digital assets securely from one unified Coinmoney wallet.',
      showHeaderLogo: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageChanged);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged() {
    setState(() {
      _pageOffset = _pageController.page ?? _currentPage.toDouble();
      _currentPage = _pageOffset.round();
    });
  }

  void _goNext() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _openWelcome();
    }
  }

  void _openWelcome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;
            final wavesTop = screenHeight * 0.55; // 55% from top (slightly lower)
            final wavesHeight = screenHeight * 0.25; // 25% height (extends to 80%)
            // Wave image width = 3 screens wide for continuous flow
            final wavesWidth = screenWidth * 3;

            return Stack(
              children: [
                // Background (z-index 0): Light icy-blue background
                Positioned.fill(
                  child: ColoredBox(
                    color: c.background,
                  ),
                ),
                // Continuous Wavy Lines (z-index 1): Spans all 3 screens, moves with swipe
                Positioned(
                  top: wavesTop,
                  left: -_pageOffset * screenWidth, // Move left as user swipes right
                  width: wavesWidth,
                  height: wavesHeight,
                  child: Image.asset(
                    'assets/waves.png',
                    fit: BoxFit.fitWidth, // Stretch across 3 screens
                  ),
                ),
                // Main content with proper layering
                Column(
                  children: [
                    // Top logo area (~12% from top)
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_slides[_currentPage].showHeaderLogo)
                            const CoinmoneyLogo(iconSize: 24, fontSize: 20),
                        ],
                      ),
                    ),
                    // Main illustration area with floating badges (z-index 2)
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _slides.length,
                        onPageChanged: (i) => setState(() => _currentPage = i),
                        itemBuilder: (context, index) {
                          return _OnboardingIllustrationWithBadges(pageIndex: index);
                        },
                      ),
                    ),
                    // Text & UI Controls (z-index 3): Heading at ~63%, Subtitle at ~71%
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Text(
                            _slides[_currentPage].title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: c.textPrimary,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _slides[_currentPage].subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 14,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Pagination dots (~77%)
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _currentPage;
                        return GestureDetector(
                          onTap: () => _pageController.animateToPage(
                            i,
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOut,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 22 : 12,
                            height: 4,
                            decoration: BoxDecoration(
                              color: active ? AppColors.primaryBlue : c.textMuted,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        );
                      }),
                    ),
                    // Next/Get Started button (~81%-87%)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      child: PrimaryButton(
                        label: _currentPage == _slides.length - 1
                            ? 'Get Started'
                            : 'Next',
                        onPressed: _goNext,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Onboarding illustration with floating crypto badges positioned per design mockup
class _OnboardingIllustrationWithBadges extends StatelessWidget {
  const _OnboardingIllustrationWithBadges({required this.pageIndex});

  final int pageIndex;

  @override
  Widget build(BuildContext context) {
    final assetName = switch (pageIndex) {
      0 => 'assets/onboarding_1.svg',
      1 => 'assets/onboarding_2.svg',
      2 => 'assets/onboarding_3.svg',
      _ => 'assets/onboarding_1.svg',
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        // Positions as percentages from the design mockup
        // Screen 1 (pageIndex 0): Ethereum top center, Bitcoin left, Solana right
        // Screen 2 (pageIndex 1): Bitcoin upper-left, Solana top-center, Ethereum upper-right
        // Screen 3 (pageIndex 2): Solana upper-left, Bitcoin upper-right, Ethereum lower-left

        List<Widget> badges = [];
        const badgeSize = 28.0;

        if (pageIndex == 0) {
          // Screen 1: Businessman on isometric platforms
          badges = [
            // Ethereum: Centered directly above illustration (top: ~19%, left: 50%)
            Positioned(
              top: height * 0.19,
              left: width * 0.5,
              child: Transform.translate(
                offset: const Offset(-badgeSize / 2, 0),
                child: const CoinBadge(symbol: 'ETH', size: badgeSize),
              ),
            ),
            // Bitcoin: Far left of illustration, mid-height (top: ~33%, left: ~9%)
            Positioned(
              top: height * 0.33,
              left: width * 0.09,
              child: const CoinBadge(symbol: 'BTC', size: badgeSize),
            ),
            // Solana: Far right of illustration, mid-height (top: ~33%, right: ~9%)
            Positioned(
              top: height * 0.33,
              right: width * 0.09,
              child: const CoinBadge(symbol: 'SOL', size: badgeSize),
            ),
          ];
        } else if (pageIndex == 1) {
          // Screen 2: Isometric smartphone with 3D charts
          badges = [
            // Bitcoin: Upper-left above coin stack (top: ~26%, left: ~30%)
            Positioned(
              top: height * 0.26,
              left: width * 0.30,
              child: const CoinBadge(symbol: 'BTC', size: badgeSize),
            ),
            // Solana: Top-center above chart peaks (top: ~23.5%, left: ~49%)
            Positioned(
              top: height * 0.235,
              left: width * 0.49,
              child: Transform.translate(
                offset: const Offset(-badgeSize / 2, 0),
                child: const CoinBadge(symbol: 'SOL', size: badgeSize),
              ),
            ),
            // Ethereum: Upper-right above blue chart peak (top: ~21.5%, left: ~67%)
            Positioned(
              top: height * 0.215,
              left: width * 0.67,
              child: const CoinBadge(symbol: 'ETH', size: badgeSize),
            ),
          ];
        } else {
          // Screen 3: Laptop connected to security/cloud blocks
          badges = [
            // Solana: Upper-left above left translucent cube (top: ~28.5%, left: ~24%)
            Positioned(
              top: height * 0.285,
              left: width * 0.24,
              child: const CoinBadge(symbol: 'SOL', size: badgeSize),
            ),
            // Bitcoin: Upper-right above right isometric block (top: ~29.5%, right: ~16%)
            Positioned(
              top: height * 0.295,
              right: width * 0.16,
              child: const CoinBadge(symbol: 'BTC', size: badgeSize),
            ),
            // Ethereum: Lower-left below laptop, near bottom-left block (top: ~47.5%, left: ~29%)
            Positioned(
              top: height * 0.475,
              left: width * 0.29,
              child: const CoinBadge(symbol: 'ETH', size: badgeSize),
            ),
          ];
        }

        return Stack(
          alignment: Alignment.center,
          children: [
            // Main illustration
            SizedBox(
              height: height,
              width: width,
              child: SvgPicture.asset(
                assetName,
                fit: BoxFit.contain,
              ),
            ),
            // Floating crypto badges
            ...badges,
          ],
        );
      },
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.showHeaderLogo,
  });

  final String title;
  final String subtitle;
  final bool showHeaderLogo;
}