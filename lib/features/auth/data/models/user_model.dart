import '../../domain/entities/user_entity.dart';

/// Data model — extends [UserEntity] with JSON (de)serialisation.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.firstName,
    required super.lastName,
    super.phone,
    super.phoneCountryCode,
    super.avatarUrl,
    required super.isEmailVerified,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Backend may return fullname, full_name, or separate first/last; handle all.
    final rawFullName = (json['fullname'] as String?) ?? (json['full_name'] as String?) ?? '';
    final String firstName = (json['first_name'] as String?) ??
        rawFullName.split(' ').first;
    final String lastName = (json['last_name'] as String?) ??
        () {
          final parts = rawFullName.split(' ');
          return parts.length > 1 ? parts.sublist(1).join(' ') : '';
        }();

    return UserModel(
      id: (json['id'] ?? json['user_id'] ?? '').toString(),
      email: json['email'] as String,
      firstName: firstName,
      lastName: lastName,
      phone: json['phone'] as String?,
      phoneCountryCode: json['phone_country_code'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'phone': phone,
        'phone_country_code': phoneCountryCode,
        'avatar_url': avatarUrl,
        'is_email_verified': isEmailVerified,
        'created_at': createdAt.toIso8601String(),
      };

  UserModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    String? phoneCountryCode,
    String? avatarUrl,
    bool? isEmailVerified,
    DateTime? createdAt,
  }) =>
      UserModel(
        id: id ?? this.id,
        email: email ?? this.email,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        phone: phone ?? this.phone,
        phoneCountryCode: phoneCountryCode ?? this.phoneCountryCode,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        isEmailVerified: isEmailVerified ?? this.isEmailVerified,
        createdAt: createdAt ?? this.createdAt,
      );
}
