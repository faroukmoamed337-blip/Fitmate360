import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/localization/app_localizations.dart';

/// Subscription/Plans page — showcases available plans with toggle
/// between monthly and annual billing.
class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  bool _isAnnual = false;

  final _plans = [
    _PlanData(
      name: 'Basic',
      monthly: 9.99,
      annual: 79.99,
      features: [
        'Access to 50+ workouts',
        'Basic progress tracking',
        'Community access',
      ],
      color: AppColors.background,
    ),
    _PlanData(
      name: 'Pro',
      monthly: 19.99,
      annual: 149.99,
      features: [
        'Access to 200+ workouts',
        'Advanced analytics',
        'Custom workout plans',
        'Priority support',
        'Nutrition guides',
      ],
      color: AppColors.primary,
      isPopular: true,
    ),
    _PlanData(
      name: 'Elite',
      monthly: 39.99,
      annual: 299.99,
      features: [
        'Unlimited workouts',
        'AI-powered coaching',
        '1-on-1 trainer sessions',
        'Full nutrition planning',
        'Priority support 24/7',
        'Exclusive content',
      ],
      color: AppColors.border,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Choose Your Plan'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Billing Toggle ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.background),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ToggleButton(
                    label: context.tr('monthly'),
                    isSelected: !_isAnnual,
                    onTap: () => setState(() => _isAnnual = false),
                  ),
                  _ToggleButton(
                    label: context.tr('Annual  🔥 Save up to 35%'),
                    isSelected: _isAnnual,
                    onTap: () => setState(() => _isAnnual = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Plan Cards ───────────────────────────────────────────────────
            ..._plans.map(
              (plan) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _PlanCard(
                  plan: plan,
                  isAnnual: _isAnnual,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Data & Widgets ─────────────────────────────────────────────────────────────

class _PlanData {
  final String name;
  final double monthly;
  final double annual;
  final List<String> features;
  final Color color;
  final bool isPopular;

  const _PlanData({
    required this.name,
    required this.monthly,
    required this.annual,
    required this.features,
    required this.color,
    this.isPopular = false,
  });

  double get price => 0; // override in use
}

class _ToggleButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodyLarge.copyWith(
            color: isSelected ? Colors.white : AppColors.cardBg,
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final _PlanData plan;
  final bool isAnnual;

  const _PlanCard({required this.plan, required this.isAnnual});

  double get _price => isAnnual ? plan.annual : plan.monthly;
  String _period(BuildContext context) => isAnnual ? context.tr('/year') : context.tr('/month');

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: plan.isPopular ? plan.color : AppColors.background,
              width: plan.isPopular ? 2 : 1,
            ),
            gradient: plan.isPopular
                ? LinearGradient(
                    colors: [plan.color.withOpacity(0.08), Colors.transparent],
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(context.tr(plan.name),
                      style: AppTextStyles.bodyLarge
                          .copyWith(color: plan.color)),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '\$${_price.toStringAsFixed(2)}',
                          style: AppTextStyles.bodyLarge
                              .copyWith(color: plan.color),
                        ),
                        TextSpan(
                          text: _period(context),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...plan.features.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: plan.color, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(context.tr(f), style: AppTextStyles.bodyMedium)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: plan.color,
                ),
                child: Text(context.tr('Get Started')),
              ),
            ],
          ),
        ),
        if (plan.isPopular)
          PositionedDirectional(
            top: 16,
            end: 72,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: plan.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(context.tr('POPULAR'),
                  style: AppTextStyles.bodyLarge
                      .copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}
