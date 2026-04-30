import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

/// Concrete implementation of [AuthRepository].
/// Lives in the data layer — talks to the API.
class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;
  final TokenService _tokenService;

  AuthRepositoryImpl({
    Dio? dio,
    TokenService? tokenService,
  })  : _dio = dio ?? DioClient.instance.dio,
        _tokenService = tokenService ?? TokenService();

  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );
      final user = UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
      await _tokenService.saveTokens(
        accessToken: response.data['access_token'] as String,
        refreshToken: response.data['refresh_token'] as String,
      );
      return Success(user);
    } on DioException catch (e) {
      return Failure(e.error is AppException
          ? e.error as AppException
          : AppException.server(message: e.message));
    } catch (e) {
      return Failure(const AppException.unknown());
    }
  }

  @override
  Future<Result<UserEntity>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'password': password,
        },
      );
      final user = UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
      await _tokenService.saveTokens(
        accessToken: response.data['access_token'] as String,
        refreshToken: response.data['refresh_token'] as String,
      );
      return Success(user);
    } on DioException catch (e) {
      return Failure(e.error is AppException
          ? e.error as AppException
          : AppException.server(message: e.message));
    } catch (_) {
      return Failure(const AppException.unknown());
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
      await _tokenService.clearTokens();
      return const Success(null);
    } catch (_) {
      await _tokenService.clearTokens(); // Always clear local tokens
      return const Success(null);
    }
  }

  @override
  Future<Result<void>> sendOtp(String email) async {
    try {
      await _dio.post(ApiEndpoints.sendOtp, data: {'email': email});
      return const Success(null);
    } on DioException catch (e) {
      return Failure(e.error is AppException
          ? e.error as AppException
          : AppException.server(message: e.message));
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
      return Success(response.data['verified'] as bool? ?? false);
    } on DioException catch (e) {
      return Failure(e.error is AppException
          ? e.error as AppException
          : AppException.server(message: e.message));
    }
  }

  @override
  Future<Result<void>> forgotPassword(String email) async {
    try {
      await _dio.post(ApiEndpoints.forgotPassword, data: {'email': email});
      return const Success(null);
    } on DioException catch (e) {
      return Failure(AppException.server(message: e.message));
    }
  }

  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.resetPassword,
        data: {'token': token, 'password': newPassword},
      );
      return const Success(null);
    } on DioException catch (e) {
      return Failure(AppException.server(message: e.message));
    }
  }

  @override
  Future<Result<UserEntity>> getProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.profile);
      final user = UserModel.fromJson(response.data as Map<String, dynamic>);
      return Success(user);
    } on DioException catch (e) {
      return Failure(e.error is AppException
          ? e.error as AppException
          : AppException.server(message: e.message));
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _tokenService.getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
