import '../../../../core/errors/result.dart';
import '../entities/user_entity.dart';
import '../register_form_data.dart';
import '../repositories/auth_repository.dart';

// ────────────────────────────────────────────────────────────────────────────
// Login
// ────────────────────────────────────────────────────────────────────────────
class LoginUseCase {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<UserEntity>> call({
    required String email,
    required String password,
  }) =>
      _repository.login(email: email, password: password);
}

// ────────────────────────────────────────────────────────────────────────────
// Register (5-step merged)
// ────────────────────────────────────────────────────────────────────────────
class RegisterUseCase {
  const RegisterUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<UserEntity>> call(RegisterFormData formData) =>
      _repository.register(formData);
}

// ────────────────────────────────────────────────────────────────────────────
// Social Login
// ────────────────────────────────────────────────────────────────────────────
class SocialLoginGoogleUseCase {
  const SocialLoginGoogleUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<UserEntity>> call({required String idToken}) =>
      _repository.socialLoginGoogle(idToken: idToken);
}

class SocialLoginFacebookUseCase {
  const SocialLoginFacebookUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<UserEntity>> call({required String accessToken}) =>
      _repository.socialLoginFacebook(accessToken: accessToken);
}

class SocialLoginXUseCase {
  const SocialLoginXUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<UserEntity>> call({
    required String authorizationCode,
    required String codeVerifier,
    String redirectUri = 'fitmate360://auth/x/callback',
  }) =>
      _repository.socialLoginX(
        authorizationCode: authorizationCode,
        codeVerifier: codeVerifier,
        redirectUri: redirectUri,
      );
}

// ────────────────────────────────────────────────────────────────────────────
// Logout
// ────────────────────────────────────────────────────────────────────────────
class LogoutUseCase {
  const LogoutUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.logout();
}
