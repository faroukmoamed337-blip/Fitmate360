import '../../../../core/errors/result.dart';
import '../entities/lookup_entities.dart';

abstract class LookupRepository {
  /// Fetch all dictionary items.
  /// Sends: POST /lookup/dictionary.php with {"group_name": "all"}
  Future<Result<DictionaryEntity>> getDictionary();

  /// Fetch a single dictionary group.
  /// Sends: POST /lookup/dictionary.php with {"group_name": "<groupName>"}
  Future<Result<DictionaryEntity>> getDictionaryGroup(String groupName);
}
