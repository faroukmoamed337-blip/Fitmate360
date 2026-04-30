import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_textfield.dart';
import '../../../../shared/widgets/social_login_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 8, height: 8, color: Colors.red),
                          const SizedBox(width: 4),
                          const Text('fit', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1)),
                        ],
                      ),
                      const Text('mate', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1)),
                      const Text('360', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary, height: 1)),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(onPressed: () {}, icon: const Icon(Icons.dark_mode_outlined)),
                      IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 40),
              const Text('Sign In To', style: AppTextStyles.h2),
              const Text('Your Account', style: AppTextStyles.h2),
              const SizedBox(height: 40),
              
              const CustomTextField(
                hintText: 'Email/Phone Login',
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: 16),
              const CustomTextField(
                hintText: 'Password',
                isPassword: true,
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Login',
                onPressed: () => context.go('/home'),
              ),
              const SizedBox(height: 20),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: false, 
                        onChanged: (v) {},
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      const Text('Remember Me', style: AppTextStyles.bodySmall),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () {},
                    label: const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                    icon: Text(
                      'Register Now', 
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              
              Row(
                children: [
                  SocialLoginButton(
                    icon: Icons.g_mobiledata, 
                    label: 'Google', 
                    onTap: () {},
                  ),
                  const SizedBox(width: 12),
                  SocialLoginButton(
                    icon: Icons.facebook, 
                    label: 'Facebook', 
                    onTap: () {},
                  ),
                  const SizedBox(width: 12),
                  SocialLoginButton(
                    icon: Icons.close, 
                    label: 'X', 
                    onTap: () {},
                  ),
                ],
              ),
              
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => context.pop(),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      fixedSize: const Size(100, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Back', style: TextStyle(color: Colors.white)),
                  ),
                  CustomButton(
                    text: 'Next',
                    width: 100,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
