import '../../core/app_constants.dart';
import '../models/challenge_model.dart';
import '../providers/local_storage_provider.dart';

/// Repositorio de retos culturales.
class ChallengeRepository {
  final LocalStorageProvider _storage;

  ChallengeRepository(this._storage);

  List<ChallengeModel> getAll() {
    final challenges = _storage
        .readAll(AppConstants.challengesBox)
        .map(ChallengeModel.fromMap)
        .toList();
    challenges.sort((a, b) => b.endDate.compareTo(a.endDate));
    return List<ChallengeModel>.unmodifiable(challenges);
  }

  ChallengeModel? getById(String id) {
    final map = _storage.readByKey(AppConstants.challengesBox, id.trim());
    return map == null ? null : ChallengeModel.fromMap(map);
  }

  Future<void> save(ChallengeModel challenge) async {
    await _storage.write(
      AppConstants.challengesBox,
      challenge.id,
      challenge.toMap(),
    );
  }

  Future<void> saveAll(List<ChallengeModel> challenges) async {
    final entries = <String, Map<String, dynamic>>{
      for (final challenge in challenges) challenge.id: challenge.toMap(),
    };
    await _storage.writeAll(AppConstants.challengesBox, entries);
  }
}
