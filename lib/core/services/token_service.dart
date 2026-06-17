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
  Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: AppConstants.accessTokenKey);
    } catch (e) {
      // Catch OperationError on Web
      return null;
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: AppConstants.refreshTokenKey);
    } catch (e) {
      return null;
    }
  }

  // ── Write ─────────────────────────────────────────────────────────────────────
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await Future.wait([
        _storage.write(key: AppConstants.accessTokenKey, value: accessToken),
        _storage.write(key: AppConstants.refreshTokenKey, value: refreshToken),
      ]);
    } catch (e) {
      // Ignore on web if WebCrypto fails
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────────
  Future<void> clearTokens() async {
    try {
      await Future.wait([
        _storage.delete(key: AppConstants.accessTokenKey),
        _storage.delete(key: AppConstants.refreshTokenKey),
        clearUserData(),
      ]);
    } catch (e) {
      // Ignore
    }
  }

  // ── User Data ─────────────────────────────────────────────────────────────────
  Future<void> saveUserData({
    required String fullname,
    required String email,
    String? phone,
    String? phoneCountryCode,
  }) async {
    try {
      await Future.wait([
        _storage.write(key: AppConstants.userFullnameKey, value: fullname),
        _storage.write(key: AppConstants.userEmailKey, value: email),
        if (phone != null) _storage.write(key: AppConstants.userPhoneKey, value: phone),
        if (phoneCountryCode != null) _storage.write(key: AppConstants.userPhoneCountryCodeKey, value: phoneCountryCode),
      ]);
    } catch (e) {
      // Ignore
    }
  }

  Future<Map<String, String?>> getUserData() async {
    try {
      final fullname = await _storage.read(key: AppConstants.userFullnameKey);
      final email = await _storage.read(key: AppConstants.userEmailKey);
      final phone = await _storage.read(key: AppConstants.userPhoneKey);
      final phoneCountryCode = await _storage.read(key: AppConstants.userPhoneCountryCodeKey);
      
      return {
        'fullname': fullname,
        'email': email,
        'phone': phone,
        'phone_country_code': phoneCountryCode,
      };
    } catch (e) {
      return {
        'fullname': null,
        'email': null,
        'phone': null,
        'phone_country_code': null,
      };
    }
  }

  Future<void> clearUserData() async {
    try {
      await Future.wait([
        _storage.delete(key: AppConstants.userFullnameKey),
        _storage.delete(key: AppConstants.userEmailKey),
        _storage.delete(key: AppConstants.userPhoneKey),
        _storage.delete(key: AppConstants.userPhoneCountryCodeKey),
      ]);
    } catch (e) {
      // Ignore
    }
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

      final data = response.data as Map<String, dynamic>;
      final innerData = data['data'] as Map<String, dynamic>?;
      final authData = innerData?['auth'] as Map<String, dynamic>?;

      final newAccess = (
        data['access_token'] ??
        data['token'] ??
        innerData?['access_token'] ??
        innerData?['token'] ??
        authData?['access_token']
      ) as String?;

      final newRefresh = (
        data['refresh_token'] ??
        innerData?['refresh_token'] ??
        authData?['refresh_token']
      ) as String?;

      if (newAccess != null && newAccess.isNotEmpty &&
          newRefresh != null && newRefresh.isNotEmpty) {
        await saveTokens(accessToken: newAccess, refreshToken: newRefresh);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
