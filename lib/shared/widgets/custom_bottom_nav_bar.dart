import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/localization/app_localizations.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final navBgColor = isDark ? const Color(0xff010011) : theme.colorScheme.surface;

    return Container(
      height: 85,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: navBgColor,
        border: isDark
            ? null
            : Border(
                top: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.15),
                  width: 1,
                ),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            image: "assets/icons/home_icon.svg",
            title: context.tr("Home"),
            selected: currentIndex == 0,
            onTap: () => onTap?.call(0),
          ),
          _NavItem(
            image: "assets/icons/workouts.svg",
            title: context.tr("Workouts"),
            selected: currentIndex == 1,
            onTap: () => onTap?.call(1),
          ),
          _NavItem(
            image: "assets/icons/meal_icon.svg",
            title: context.tr("Meal"),
            selected: currentIndex == 2,
            onTap: () => onTap?.call(2),
          ),
          _NavItem(
            image: "assets/icons/ai_icon.svg",
            title: context.tr("AI Coach"),
            selected: currentIndex == 3,
            onTap: () => onTap?.call(3),
          ),
          _NavItem(
            image: "assets/icons/profile_icon.svg",
            title: context.tr("Profile"),
            selected: currentIndex == 4,
            onTap: () => onTap?.call(4),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String image;
  final String title;
  final bool selected;
  final VoidCallback? onTap;

  const _NavItem({
    required this.image,
    required this.title,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedColor = isDark ? const Color(0xff00CFFF) : theme.colorScheme.primary;
    final unselectedColor = isDark ? Colors.white54 : theme.colorScheme.onSurfaceVariant;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: double.infinity,
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  image,
                  colorFilter: ColorFilter.mode(
                    selected ? selectedColor : unselectedColor,
                    BlendMode.srcIn,
                  ),
                  height: 24,
                ),

                const SizedBox(height: 6),

                Text(
                  title,
                  style: TextStyle(
                    color: selected ? selectedColor : unselectedColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
