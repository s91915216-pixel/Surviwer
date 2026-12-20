import 'package:drift/drift.dart';

import '../../../../core/storage/local_database/app_database.dart';
import '../../domain/entities/sync_item.dart';
import '../../domain/repositories/sync_repository.dart';

class LocalSyncRepository implements SyncRepository {
  LocalSyncRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> enqueue(SyncItem item) async {
    await _database
        .into(_database.syncQueueEntries)
        .insertOnConflictUpdate(
          SyncQueueEntriesCompanion.insert(
            id: item.id,
            entityType: item.entityType,
            entityId: item.entityId,
            operation: item.operation.name,
            payloadJson: item.payloadJson,
            status: item.status.name,
            attemptCount: Value(item.attemptCount),
            availableAt: item.availableAt,
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }

  @override
  Future<List<SyncItem>> pendingItems() async {
    final rows =
        await (_database.select(_database.syncQueueEntries)..where(
              (entry) =>
                  entry.status.equals(SyncStatus.pending.name) &
                  entry.availableAt.isSmallerOrEqualValue(
                    DateTime.now().toUtc(),
                  ),
            ))
            .get();
    return rows
        .map(
          (row) => SyncItem(
            id: row.id,
            entityType: row.entityType,
            entityId: row.entityId,
            operation: SyncOperation.values.byName(row.operation),
            payloadJson: row.payloadJson,
            status: SyncStatus.values.byName(row.status),
            attemptCount: row.attemptCount,
            availableAt: row.availableAt,
          ),
        )
        .toList();
  }
}
