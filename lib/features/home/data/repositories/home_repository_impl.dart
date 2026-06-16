import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/entities/home_entities.dart';
import '../models/home_models.dart';

class HomeRepositoryImpl implements HomeRepository {
  final Dio _dio;

  HomeRepositoryImpl({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  @override
  Future<Result<HomeDataEntity>> getHomeData([String? date]) async {
    try {
      final payload = <String, dynamic>{};
      if (date != null) {
        payload['date'] = date;
      }
      final response = await _dio.post(
        ApiEndpoints.homePage,
        data: payload,
      );
      final data = _extractData(response.data);
      return Success(HomeDataModel.fromJson(data));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (e) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Map<String, dynamic> _extractData(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      if (responseData['data'] is Map<String, dynamic>) {
        return responseData['data'];
      }
      return responseData;
    }
    return {};
  }

  AppException _dioToApp(DioException e) {
    if (e.error is AppException) return e.error as AppException;
    return AppException.server(
      message: e.response?.data?['message'] as String? ?? e.message,
      statusCode: e.response?.statusCode,
    );
  }
}
