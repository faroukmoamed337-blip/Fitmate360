import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../shared/widgets/primary_button.dart';

/// User profile page — shows info, theme toggle, language toggle, logout.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Avatar ────────────────────────────────────────────────────────
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: AppColors.primary.withOpacity(0.15),
                    child: Text(
                      user?.firstName.substring(0, 1).toUpperCase() ?? 'U',
                      style: AppTextStyles.bodyLarge
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_outlined,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(user?.fullName ?? 'User',
                style: AppTextStyles.bodyLarge),
            Text(user?.email ?? '',
                style: AppTextStyles.bodyMedium),
            const SizedBox(height: 28),

            // ── Info Cards ────────────────────────────────────────────────────
            _InfoCard(
              children: [
                _InfoTile(
                  icon: Icons.person_outline,
                  label: 'Name',
                  value: user?.fullName ?? '-',
                ),
                _InfoTile(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: user?.email ?? '-',
                ),
                _InfoTile(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: user?.phone ?? 'Not set',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Settings Card ─────────────────────────────────────────────────
            _InfoCard(
              children: [
                // Dark Mode Toggle
                ListTile(
                  leading: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark Mode'),
                  trailing: Switch.adaptive(
                    value: themeProvider.isDarkMode,
                    activeColor: AppColors.primary,
                    onChanged: (_) => themeProvider.toggleTheme(),
                  ),
                ),
                const Divider(height: 1),

                // Language Toggle
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: const Text('Language'),
                  trailing: GestureDetector(
                    onTap: () => localeProvider.toggleLocale(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        localeProvider.isArabic ? '🇦🇪 العربية' : '🇺🇸 English',
                        style: AppTextStyles.bodyLarge
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),

                // Notifications
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notifications'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Logout Button ─────────────────────────────────────────────────
            PrimaryButton(
              label: 'Logout',
              isOutlined: true,
              icon: Icons.logout_rounded,
              onPressed: () async {
                await auth.logout();
              },
            ),
            const SizedBox(height: 8),
            Text('FitMate360 v1.0.0',
                style: AppTextStyles.bodyLarge),
          ],
        ),
      ),
    );
  }
}

// ── Internal Widgets ──────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label,
          style: AppTextStyles.bodySmall
              .copyWith(color: AppColors.background)),
      subtitle: Text(value, style: AppTextStyles.bodyMedium),
    );
  }
}
