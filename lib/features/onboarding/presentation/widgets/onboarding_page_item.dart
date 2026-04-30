import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class OnboardingPageItem extends StatelessWidget {
  final String title;
  final String description;
  final bool isFirstPage;

  const OnboardingPageItem({
    super.key,
    required this.title,
    required this.description,
    this.isFirstPage = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (isFirstPage) ...[
          const SizedBox(height: 60),
          Text(
            title.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppTextStyles.h2.copyWith(letterSpacing: 1.5),
          ),
          const SizedBox(height: 40),
        ],
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.2),
                  AppColors.surface,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                isFirstPage ? Icons.fitness_center : Icons.directions_run,
                size: 100,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        if (!isFirstPage) ...[
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.h2,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
        const SizedBox(height: 140), // Space for bottom logo/next
      ],
    );
  }
}
