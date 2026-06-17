import '../../../../core/errors/result.dart';
import '../entities/user_entity.dart';
import '../register_form_data.dart';

/// Domain-layer contract for all authentication operations.
/// The presentation layer ONLY depends on this interface.
abstract interface class AuthRepository {
  // ── Email / Password ───────────────────────────────────────────────────────
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  });

  /// Full 5-step registration — sends [RegisterFormData] as one merged request.
  Future<Result<UserEntity>> register(RegisterFormData formData);

  Future<Result<void>> logout();

  // ── Social Login ───────────────────────────────────────────────────────────
  Future<Result<UserEntity>> socialLoginGoogle({required String idToken});

  Future<Result<UserEntity>> socialLoginFacebook({required String accessToken});

  Future<Result<UserEntity>> socialLoginX({
    required String authorizationCode,
    required String codeVerifier,
    String redirectUri,
  });

  // ── OTP / Password Recovery ────────────────────────────────────────────────
  Future<Result<void>> sendOtp(String email);

  Future<Result<bool>> verifyOtp({
    required String email,
    required String otp,
  });

  Future<Result<void>> forgotPassword(String email);

  Future<Result<void>> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  });

  // ── Session ────────────────────────────────────────────────────────────────
  Future<Result<UserEntity>> getProfile();
  Future<UserEntity?> getLocalProfile();
  Future<bool> isAuthenticated();
}
