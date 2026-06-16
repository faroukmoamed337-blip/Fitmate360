import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import 'custom_bottom_nav_bar.dart';

/// Bottom navigation shell wrapping the main app routes.
class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _pages = [
    AppConstants.homeRoute,
    AppConstants.workoutsRoute,
    AppConstants.mealRoute,
    AppConstants.aiCoachRoute,
    AppConstants.profileRoute,
  ];

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith(AppConstants.workoutsRoute)) return 1;
    if (location.startsWith(AppConstants.mealRoute)) return 2;
    if (location.startsWith(AppConstants.aiCoachRoute)) return 3;
    if (location.startsWith(AppConstants.profileRoute)) return 4;
    return 0; // Default to Home
  }

  void _onTap(int index) {
    context.go(_pages[index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: _onTap,
      ),
    );
  }
}
