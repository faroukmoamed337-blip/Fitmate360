import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../network/dio_client.dart';
import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';

/// Manages access/refresh tokens in secure storage.
/// Used by [TokenInterceptor] and [AuthRepository].
class TokenService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ── Read ──────────────────────────────────────────────────────────────────────
  Future<String?> getAccessToken() =>
      _storage.read(key: AppConstants.accessTokenKey);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConstants.refreshTokenKey);

  // ── Write ─────────────────────────────────────────────────────────────────────
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: AppConstants.accessTokenKey, value: accessToken),
      _storage.write(key: AppConstants.refreshTokenKey, value: refreshToken),
    ]);
  }

  // ── Delete ────────────────────────────────────────────────────────────────────
  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: AppConstants.accessTokenKey),
      _storage.delete(key: AppConstants.refreshTokenKey),
    ]);
  }

  // ── Refresh ───────────────────────────────────────────────────────────────────
  /// Attempts to refresh the access token. Returns true on success.
  Future<bool> refreshToken() async {
    try {
      final refresh = await getRefreshToken();
      if (refresh == null) return false;

      final response = await Dio().post(
        '${AppConstants.baseUrl}${ApiEndpoints.refreshToken}',
        data: {'refresh_token': refresh},
      );

      final newAccess = response.data['access_token'] as String?;
      final newRefresh = response.data['refresh_token'] as String?;

      if (newAccess != null && newRefresh != null) {
        await saveTokens(accessToken: newAccess, refreshToken: newRefresh);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
