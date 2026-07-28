import '../entities/assessment.dart';

/// Abstract contract for assessment persistence, so the UI / providers
/// never talk to SQLite directly.
abstract class AssessmentRepository {
  Future<List<Assessment>> getAll();
  Future<Assessment?> getById(int id);
  Future<int> create(Assessment assessment);
  Future<void> update(Assessment assessment);
  Future<void> delete(int id);
  Future<void> insertDemoDataIfNeeded();
}
