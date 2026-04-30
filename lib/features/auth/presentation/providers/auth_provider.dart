import 'package:flutter/foundation.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/errors/result.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

/// Auth state managed via ChangeNotifier.
/// Drives GoRouter redirect and all auth-gated UI.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthProvider(this._repository);

  // ── State ──────────────────────────────────────────────────────────────────────
  AuthStatus _status = AuthStatus.initial;
  UserEntity? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserEntity? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  // ── Init ───────────────────────────────────────────────────────────────────────
  Future<void> checkAuth() async {
    _setStatus(AuthStatus.loading);
    final loggedIn = await _repository.isAuthenticated();
    if (loggedIn) {
      final result = await _repository.getProfile();
      result.when(
        success: (user) {
          _user = user;
          _setStatus(AuthStatus.authenticated);
        },
        failure: (_) => _setStatus(AuthStatus.unauthenticated),
      );
    } else {
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  // ── Login ──────────────────────────────────────────────────────────────────────
  Future<bool> login({required String email, required String password}) async {
    _setLoading();
    final result = await _repository.login(email: email, password: password);
    return result.when(
      success: (user) {
        _user = user;
        _setStatus(AuthStatus.authenticated);
        return true;
      },
      failure: (e) {
        _setError(e.toString());
        return false;
      },
    );
  }

  // ── Register ───────────────────────────────────────────────────────────────────
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    _setLoading();
    final result = await _repository.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    return result.when(
      success: (user) {
        _user = user;
        _setStatus(AuthStatus.authenticated);
        return true;
      },
      failure: (e) {
        _setError(e.toString());
        return false;
      },
    );
  }

  // ── OTP ────────────────────────────────────────────────────────────────────────
  Future<bool> sendOtp(String email) async {
    _setLoading();
    final result = await _repository.sendOtp(email);
    return result.when(
      success: (_) {
        _setStatus(AuthStatus.unauthenticated);
        return true;
      },
      failure: (e) {
        _setError(e.toString());
        return false;
      },
    );
  }

  Future<bool> verifyOtp({required String email, required String otp}) async {
    _setLoading();
    final result = await _repository.verifyOtp(email: email, otp: otp);
    return result.when(
      success: (verified) {
        _setStatus(AuthStatus.unauthenticated);
        return verified;
      },
      failure: (e) {
        _setError(e.toString());
        return false;
      },
    );
  }

  // ── Logout ─────────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    _setStatus(AuthStatus.unauthenticated);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ── Private Helpers ────────────────────────────────────────────────────────────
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
