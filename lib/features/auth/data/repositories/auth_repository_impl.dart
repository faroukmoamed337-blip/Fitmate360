import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/register_form_data.dart';
import '../../domain/repositories/auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/user_model.dart';

/// Concrete implementation of [AuthRepository].
/// Lives in the data layer — talks directly to the API via Dio.
class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;
  final TokenService _tokenService;

  AuthRepositoryImpl({
    Dio? dio,
    TokenService? tokenService,
  })  : _dio = dio ?? DioClient.instance.dio,
        _tokenService = tokenService ?? TokenService();

  // ── Email / Password Login ─────────────────────────────────────────────────
  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final metadata = await _getDeviceMetadata();
      final payload = {
        'login': email,
        'password': password,
        ...metadata,
      };

      final response = await _dio.post(
        ApiEndpoints.login,
        data: payload,
      );
      return await _handleAuthResponse(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (e, st) {
      debugPrint('Unexpected error in login: $e');
      debugPrint('Stacktrace: $st');
      return Failure(AppException.server(message: e.toString()));
    }
  }

  // ── 5-Step Registration ────────────────────────────────────────────────────
  @override
  Future<Result<UserEntity>> register(RegisterFormData formData) async {
    try {
      // Ensure BMI is computed before sending
      formData.computeBmi();
      final response = await _dio.post(
        ApiEndpoints.register,
        data: formData.toJson(),
      );
      return await _handleAuthResponse(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Social Login ───────────────────────────────────────────────────────────
  @override
  Future<Result<UserEntity>> socialLoginGoogle({
    required String idToken,
  }) async {
    return _socialLogin({'provider': 'GOOGLE', 'id_token': idToken});
  }

  @override
  Future<Result<UserEntity>> socialLoginFacebook({
    required String accessToken,
  }) async {
    return _socialLogin({'provider': 'FACEBOOK', 'access_token': accessToken});
  }

  @override
  Future<Result<UserEntity>> socialLoginX({
    required String authorizationCode,
    required String codeVerifier,
    String redirectUri = 'fitmate360://auth/x/callback',
  }) async {
    return _socialLogin({
      'provider': 'X',
      'authorization_code': authorizationCode,
      'code_verifier': codeVerifier,
      'redirect_uri': redirectUri,
    });
  }

  Future<Result<UserEntity>> _socialLogin(Map<String, dynamic> payload) async {
    try {
      final metadata = await _getDeviceMetadata();
      final fullPayload = {
        ...payload,
        ...metadata,
      };

      final response = await _dio.post(ApiEndpoints.socialLogin, data: fullPayload);
      return await _handleAuthResponse(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  @override
  Future<Result<void>> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (_) {
      // Proceed regardless — local tokens must be cleared
    } finally {
      await _tokenService.clearTokens();
    }
    return const Success(null);
  }

  // ── OTP ────────────────────────────────────────────────────────────────────
  @override
  Future<Result<void>> sendOtp(String email) async {
    try {
      await _dio.post(ApiEndpoints.sendOtp, data: {'email': email});
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    }
  }

  @override
  Future<Result<bool>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyOtp,
        data: {'email': email, 'otp': otp},
      );
      final innerData = response.data['data'] as Map<String, dynamic>?;
      final verified = innerData?['verified'] as bool? ?? false;
      return Success(verified);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    }
  }

  // ── Password Recovery ──────────────────────────────────────────────────────
  @override
  Future<Result<void>> forgotPassword(String email) async {
    try {
      await _dio.post(ApiEndpoints.forgotPassword, data: {'email': email});
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    }
  }

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.resetPassword,
        data: {'email': email, 'otp': token, 'new_password': newPassword},
      );
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    }
  }

  // ── Profile ────────────────────────────────────────────────────────────────
  @override
  Future<Result<UserEntity>> getProfile() async {
    try {
      // 'x-skip-token-clear' tells TokenInterceptor not to wipe tokens
      // if this probe call fails (avoids logout on transient errors at startup).
      final response = await _dio.get(
        ApiEndpoints.profile,
        options: Options(extra: {'x-skip-token-clear': true}),
      );
      final user = UserModel.fromJson(
        (response.data['user'] ?? response.data) as Map<String, dynamic>,
      );

      // Persist the updated profile data locally
      await _tokenService.saveUserData(
        fullname: user.fullName,
        email: user.email,
        phone: user.phone,
        phoneCountryCode: user.phoneCountryCode,
      );

      return Success(user);
  } on DioException catch (e) {
      return Failure(_dioToApp(e));
    }
  }


  @override
  Future<UserEntity?> getLocalProfile() async {
    final data = await _tokenService.getUserData();
    final fullname = data['fullname'];
    final email = data['email'];
    
    debugPrint('Loaded fullname: $fullname');

    if (fullname == null || email == null) return null;

    final parts = fullname.split(' ');
    final firstName = parts.first;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    return UserModel(
      id: '', // Not strictly needed for local profile view, could be persisted if needed.
      email: email,
      firstName: firstName,
      lastName: lastName,
      phone: data['phone'],
      phoneCountryCode: data['phone_country_code'],
      isEmailVerified: true,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _tokenService.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ── Private Helpers ────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _getDeviceMetadata() async {
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
    } catch (_) {
      fcmToken = "token-fetch-failed";
    }

    // In a real production app, use device_info_plus and package_info_plus 
    // to populate the UUID, name, model, and app version.
    return {
      "device_uuid": "device-uuid-placeholder", 
      "platform": kIsWeb ? "web" : defaultTargetPlatform.name,
      "device_name": "FitMate Device", 
      "device_model": "Generic Smartphone", 
      "os_version": "unknown",
      "app_version": "1.0.0", 
      "fcm_token": fcmToken ?? "no-token",
      "biometric_capable": false
    };
  }

  /// Parses the auth response, saves tokens, and returns a [UserEntity].
  /// Backend may use `access_token` or `token` — we handle both.
  Future<Result<UserEntity>> _handleAuthResponse(Map<String, dynamic> data) async {
    try {
      if (data['success'] == false) {
        return Failure(AppException.server(message: data['message'] as String? ?? 'Authentication failed'));
      }

      final innerData = data['data'] as Map<String, dynamic>?;
      
      final userJson = (data['user'] ?? innerData?['user'] ?? innerData ?? data) as Map<String, dynamic>;
      
      debugPrint('API fullname: ${userJson['fullname']}');
      
      final user = UserModel.fromJson(userJson);
      
      debugPrint('Model fullname: ${user.firstName} ${user.lastName}');
      debugPrint('Entity fullname: ${user.fullName}');

      final authData = innerData?['auth'] as Map<String, dynamic>?;

      final accessToken = (
        data['access_token'] ?? 
        data['token'] ?? 
        innerData?['access_token'] ?? 
        innerData?['token'] ?? 
        authData?['access_token'] ?? 
        ''
      ) as String;

      final refreshToken = (
        data['refresh_token'] ?? 
        innerData?['refresh_token'] ?? 
        authData?['refresh_token'] ?? 
        ''
      ) as String;

      // Await token persistence to ensure it's written before any navigation.
      if (accessToken.isNotEmpty) {
        await _tokenService.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      }

      debugPrint('Saving fullname: ${user.fullName}');
      
      // Save user data for Profile Screen persistence
      await _tokenService.saveUserData(
        fullname: user.fullName,
        email: user.email,
        phone: user.phone,
        phoneCountryCode: user.phoneCountryCode,
      );

      return Success(user);
    } catch (e) {
      return Failure(AppException.server(message: 'Failed to parse response.'));
    }
  }

  AppException _dioToApp(DioException e) {
    if (e.error is AppException) return e.error as AppException;
    
    String? serverMessage;
    final data = e.response?.data;
    if (data is Map) {
      serverMessage = data['message'] as String?;
    }
    
    return AppException.server(
      message: serverMessage ?? e.message,
      statusCode: e.response?.statusCode,
    );
  }
}
