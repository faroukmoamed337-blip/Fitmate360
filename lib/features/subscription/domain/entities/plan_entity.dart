import 'package:equatable/equatable.dart';

class PlanEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final double monthlyPrice;
  final double annualPrice;
  final List<String> features;
  final bool isPopular;
  final bool isCurrent;

  const PlanEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.monthlyPrice,
    required this.annualPrice,
    required this.features,
    this.isPopular = false,
    this.isCurrent = false,
  });

  double savingsPercent() {
    if (monthlyPrice == 0) return 0;
    final annualMonthly = annualPrice / 12;
    return ((monthlyPrice - annualMonthly) / monthlyPrice * 100);
  }

  @override
  List<Object?> get props => [id, name, monthlyPrice];
}
