import 'package:flutter/foundation.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/errors/app_exception.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

/// Drives GoRouter redirect and all auth-gated UI.
///
/// Thin wrapper around use-cases — no business logic lives here.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  // Use-cases
  late final LoginUseCase _loginUC;
  late final LogoutUseCase _logoutUC;
  late final SocialLoginGoogleUseCase _googleUC;
  late final SocialLoginFacebookUseCase _facebookUC;
  late final SocialLoginXUseCase _xUC;

  AuthProvider(this._repository) {
    _loginUC    = LoginUseCase(_repository);
    _logoutUC   = LogoutUseCase(_repository);
    _googleUC   = SocialLoginGoogleUseCase(_repository);
    _facebookUC = SocialLoginFacebookUseCase(_repository);
    _xUC        = SocialLoginXUseCase(_repository);
  }

  // ── State ──────────────────────────────────────────────────────────────────
  AuthStatus _status = AuthStatus.initial;
  UserEntity? _user;
  String? _errorMessage;

  AuthStatus get status       => _status;
  UserEntity? get user        => _user;
  String? get errorMessage    => _errorMessage;
  bool get isAuthenticated    => _status == AuthStatus.authenticated;
  bool get isLoading          => _status == AuthStatus.loading;

  // ── Session Check ─────────────────────────────────────────────────────────
  Future<void> checkAuth() async {
    _setStatus(AuthStatus.loading);
    final loggedIn = await _repository.isAuthenticated();
    if (loggedIn) {
      // Treat as authenticated immediately to avoid random logouts on network errors.
      
      // Load local profile for immediate display
      final localUser = await _repository.getLocalProfile();
      if (localUser != null) {
        _user = localUser;
        debugPrint('Loaded local user data successfully: fullname=${_user?.fullName}, email=${_user?.email}, phone=${_user?.phone}');
      }
      
      _setStatus(AuthStatus.authenticated);

      final result = await _repository.getProfile();
      result.when(
        success: (user) {
          _user = user;
          debugPrint('Updated user data from API successfully.');
          notifyListeners();
        },
        failure: (e) {
          // Only force logout if the server explicitly rejected the token (401).
          // If it's a 404, network error, etc., keep them logged in.
          if (e is AppException && e.statusCode == 401) {
            _setStatus(AuthStatus.unauthenticated);
            _repository.logout();
          }
        },
      );
    } else {
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  // ── Email / Password Login ─────────────────────────────────────────────────
  Future<bool> login({required String email, required String password}) async {
    _setLoading();
    final result = await _loginUC(email: email, password: password);
    return _handleUserResult(result);
  }

  // ── Social Login ───────────────────────────────────────────────────────────
  Future<bool> loginWithGoogle({required String idToken}) async {
    _setLoading();
    final result = await _googleUC(idToken: idToken);
    return _handleUserResult(result);
  }

  Future<bool> loginWithFacebook({required String accessToken}) async {
    _setLoading();
    final result = await _facebookUC(accessToken: accessToken);
    return _handleUserResult(result);
  }

  Future<bool> loginWithX({
    required String authorizationCode,
    required String codeVerifier,
    String redirectUri = 'fitmate360://auth/x/callback',
  }) async {
    _setLoading();
    final result = await _xUC(
      authorizationCode: authorizationCode,
      codeVerifier: codeVerifier,
      redirectUri: redirectUri,
    );
    return _handleUserResult(result);
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _logoutUC();
    _user = null;
    _setStatus(AuthStatus.unauthenticated);
  }

  // ── OTP helpers (delegated to repository) ──────────────────────────────────
  Future<bool> sendOtp(String email) async {
    _setLoading();
    final result = await _repository.sendOtp(email);
    return result.when(
      success: (_) { _setStatus(AuthStatus.unauthenticated); return true; },
      failure: (e) { _setError(e.toString()); return false; },
    );
  }

  Future<bool> verifyOtp({required String email, required String otp}) async {
    _setLoading();
    final result = await _repository.verifyOtp(email: email, otp: otp);
    return result.when(
      success: (verified) { _setStatus(AuthStatus.unauthenticated); return verified; },
      failure: (e) { _setError(e.toString()); return false; },
    );
  }

  Future<bool> forgotPassword(String email) async {
    _setLoading();
    final result = await _repository.forgotPassword(email);
    return result.when(
      success: (_) { _setStatus(AuthStatus.unauthenticated); return true; },
      failure: (e) { _setError(e.toString()); return false; },
    );
  }

  Future<bool> resetPassword({required String email, required String otp, required String newPassword}) async {
    _setLoading();
    final result = await _repository.resetPassword(email: email, token: otp, newPassword: newPassword);
    return result.when(
      success: (_) { _setStatus(AuthStatus.unauthenticated); return true; },
      failure: (e) { _setError(e.toString()); return false; },
    );
  }

  // ── Utilities ──────────────────────────────────────────────────────────────
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ── Private ────────────────────────────────────────────────────────────────
  bool _handleUserResult(Result<UserEntity> result) => result.when(
        success: (user) {
          _user = user;
          _setStatus(AuthStatus.authenticated);
          return true;
        },
       failure: (e) {
  _setError(_extractErrorMessage(e));
  return false;
},

      );
  String _extractErrorMessage(dynamic e) {
    if (e is AppException) {
      return e.message;
    }
    return "Something went wrong";
  }

  void _setLoading() {
    _errorMessage = null;
    _status = AuthStatus.loading;
    notifyListeners();
  }

  void _setStatus(AuthStatus s) {
    _status = s;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _status = AuthStatus.error;
    notifyListeners();
  }
}
