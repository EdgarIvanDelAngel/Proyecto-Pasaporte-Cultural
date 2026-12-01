import '../../core/app_constants.dart';
import '../models/visit_model.dart';
import '../providers/local_storage_provider.dart';

/// Repositorio de visitas registradas.
class VisitRepository {
  final LocalStorageProvider _storage;

  VisitRepository(this._storage);

  List<VisitModel> getAll() {
    final visits = _storage
        .readAll(AppConstants.visitsBox)
        .map(VisitModel.fromMap)
        .toList();
    visits.sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
    return List<VisitModel>.unmodifiable(visits);
  }

  List<VisitModel> getByUser(String userId) {
    final normalizedId = userId.trim();
    return getAll()
        .where((visit) => visit.userId == normalizedId)
        .toList(growable: false);
  }

  Future<void> save(VisitModel visit) async {
    await _storage.write(AppConstants.visitsBox, visit.id, visit.toMap());
  }
}
