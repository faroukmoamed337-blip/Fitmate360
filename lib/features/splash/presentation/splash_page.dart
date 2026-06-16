import 'package:fitmate360/core/services/token_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/asset_constants.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Setup the fade-in animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // 2. Precache the image to prevent flickering, then start the animation
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await precacheImage(const AssetImage(AssetConstants.splash), context);
      if (mounted) {
        _animationController.forward();
      }
    });

    // 3. Navigate to the next screen after delay and auth check
    _navigateAfterSplash();
  }

Future<void> _navigateAfterSplash() async {
  await Future.delayed(const Duration(milliseconds: 3000));
  if (!mounted) return;

  // ✅ هات access token الصح
  final token = await TokenService().getAccessToken();

  if (!mounted) return;

  if (token != null && token.isNotEmpty) {
    context.go('/home');
  } else {
    context.go('/HealthTipsPage');
  }
}

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFF121212), // Matching the native splash color
      body: SizedBox.expand(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Image.asset(
            AssetConstants.splash,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
