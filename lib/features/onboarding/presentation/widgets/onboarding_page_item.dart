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
    return SafeArea(
      child: Column(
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
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            /// 🔥 الصورة
            Image.asset(
              isFirstPage
                  ? 'assets/images/Rectangle 386.png'
                  : 'assets/images/physical-activity-stats-around-person.png',
              fit: BoxFit.fill,
            ),
      
            /// 🔥 Gradient Overlay (عشان النص يبان)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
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
                style: AppTextStyles.bodyMedium
                    .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          ],
          const SizedBox(height: 140), // Space for bottom logo/next
        ],
      ),
    );
  }
}
