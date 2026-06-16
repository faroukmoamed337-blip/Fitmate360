import '../../../../core/errors/result.dart';
import '../entities/home_entities.dart';

abstract class HomeRepository {
  Future<Result<HomeDataEntity>> getHomeData([String? date]);
}
