import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import '../widgets/onboarding_page_item.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'title': '',
      'description': 'Personalized workout plans tailored to your goals.',
    },
    {
      'title': 'Track Your Progress',
      'description': 'Keep track of your exercises, sets, and reps with ease.',
    },
   
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return OnboardingPageItem(
                title: _pages[index]['title']!.isEmpty
                    ? ''
                    : context.tr(_pages[index]['title']!),
                description: context.tr(_pages[index]['description']!),
                isFirstPage: index == 0,
              );
            },
          ),

          // Top Right Language Toggle
          const Positioned(
            top: 60,
            right: 20,
            child: LanguageToggleButton(),
          ),

          // Bottom Overlay
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Logo Placeholder
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: Theme.of(context).brightness == Brightness.light
                      ? BoxDecoration(
                          color: const Color(0xFF00111D),
                          borderRadius: BorderRadius.circular(8),
                        )
                      : null,
                  child: Image.asset(
                    "assets/images/fitmate360.png",
                    width: MediaQuery.of(context).size.width * 0.28,
                  ),
                ),

                // Indicators and Next
                Column(
                  children: [
                    Row(
                      children: List.generate(
                        _pages.length,
                        (index) => Container(
                          margin: const EdgeInsets.only(right: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentPage == index
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: context.tr('Next'),
                      width: 120,
                      onPressed: () {
                        if (_currentPage < _pages.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          context.go('/login');
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
