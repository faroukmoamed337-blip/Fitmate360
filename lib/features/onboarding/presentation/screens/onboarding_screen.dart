import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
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
      'title': 'Your AI Personal Trainer',
      'description': 'Personalized workout plans tailored to your goals.',
    },
    {
      'title': 'Track Your Progress',
      'description': 'Keep track of your exercises, sets, and reps with ease.',
    },
    {
      'title': 'Healthy Lifestyle',
      'description': 'Get health tips and nutritional advice to stay fit.',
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
                title: _pages[index]['title']!,
                description: _pages[index]['description']!,
                isFirstPage: index == 0,
              );
            },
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          color: Colors.red,
                          margin: const EdgeInsets.only(bottom: 2),
                        ),
                        const SizedBox(width: 4),
                        const Text('fit', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, height: 0.8)),
                      ],
                    ),
                    const Text('mate', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, height: 0.8)),
                    const Text('360', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.primary, height: 0.8)),
                  ],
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
                            color: _currentPage == index ? Colors.white : Colors.white.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Next',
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
