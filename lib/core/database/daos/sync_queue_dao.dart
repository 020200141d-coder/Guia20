import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'sync_queue_dao.g.dart';

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.db);

  // ============================================================================
  // TAREA 4: OFFLINE FIRST
  // ============================================================================

  // 📌 Agregar acción a la cola
  Future<void> addToQueue({
    required String operation,
    required String entityType,
    required int entityId,
    String? payload,
  }) async {
    await into(syncQueue).insert(
      SyncQueueCompanion(
        operation: Value(operation),
        entityType: Value(entityType),
        entityId: Value(entityId),
        payload: Value(payload),
        createdAt: Value(DateTime.now().millisecondsSinceEpoch),
        // status y retryCount tienen default → no es obligatorio
      ),
    );
  }

  // 📌 Obtener pendientes
  Future<List<SyncQueueData>> getPending() {
    return (select(syncQueue)
          ..where((q) => q.status.equals('pending')))
        .get();
  }

  // 📌 Marcar como completado
  Future<void> markAsDone(int id) async {
    await (update(syncQueue)..where((q) => q.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value('done'),
      ),
    );
  }

  // 📌 Incrementar reintentos (BONUS pro)
  Future<void> incrementRetry(int id) async {
    await customStatement(
      'UPDATE sync_queue SET retry_count = retry_count + 1 WHERE id = ?',
      [id],
    );
  }

  // 📌 Limpiar cola
  Future<int> clearQueue() => delete(syncQueue).go();
}