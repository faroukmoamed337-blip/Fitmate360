import 'package:equatable/equatable.dart';

/// Pure domain entity — no JSON, no Dio, no Flutter.
class UserEntity extends Equatable {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? phoneCountryCode;
  final String? avatarUrl;
  final bool isEmailVerified;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.phoneCountryCode,
    this.avatarUrl,
    required this.isEmailVerified,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  @override
  List<Object?> get props => [
        id, email, firstName, lastName,
        phone, phoneCountryCode, avatarUrl, isEmailVerified, createdAt,
      ];
}
