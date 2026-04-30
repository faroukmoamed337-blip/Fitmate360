import '../../../../core/errors/result.dart';
import '../entities/user_entity.dart';

/// Contract (interface) that any Auth data source must fulfil.
/// The domain layer depends ONLY on this abstract class.
abstract interface class AuthRepository {
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Result<UserEntity>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<Result<void>> logout();

  Future<Result<void>> sendOtp(String email);

  Future<Result<bool>> verifyOtp({
    required String email,
    required String otp,
  });

  Future<Result<void>> forgotPassword(String email);

  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<Result<UserEntity>> getProfile();

  Future<bool> isAuthenticated();
}
