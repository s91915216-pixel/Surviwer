import 'package:drift/drift.dart';

import 'database_connection.dart';

part 'app_database.g.dart';

class Ships extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get imoNumber => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ShipParticulars extends Table {
  TextColumn get id => text()();
  TextColumn get shipId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SurveyRecords extends Table {
  TextColumn get id => text()();
  TextColumn get shipId => text()();
  TextColumn get status => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DraftReadings extends Table {
  TextColumn get id => text()();
  TextColumn get surveyId => text()();
  TextColumn get position => text()();
  RealColumn get reading => real()();
  DateTimeColumn get capturedAt => dateTime()();
  TextColumn get observationId => text().nullable()();
  TextColumn get reviewEventId => text().nullable()();
  RealColumn get confidence => real().nullable()();
  BoolColumn get isManualOverride =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Immutable evidence captured for one OCR/manual reading attempt.
///
/// A row is never edited after capture. Corrections belong in
/// [DraftReadingReviewEvents] so the original model output remains available
/// for accuracy analysis and retraining.
class DraftReadingObservations extends Table {
  TextColumn get id => text()();
  TextColumn get surveyId => text()();
  TextColumn get station => text()();
  DateTimeColumn get capturedAt => dateTime()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get videoPath => text().nullable()();
  TextColumn get imageSha256 => text().nullable()();
  TextColumn get rawOcrText => text().nullable()();
  RealColumn get suggestedReading => real().nullable()();
  RealColumn get confidence => real().nullable()();
  TextColumn get modelVersion => text().nullable()();
  TextColumn get extractionMetadataJson => text().nullable()();
  TextColumn get source => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Append-only human/operational review history for an observation.
class DraftReadingReviewEvents extends Table {
  TextColumn get id => text()();
  TextColumn get observationId => text()();
  TextColumn get surveyId => text()();
  TextColumn get station => text()();
  TextColumn get action => text()();
  RealColumn get reviewedReading => real().nullable()();
  TextColumn get correctionReason => text().nullable()();
  TextColumn get reviewerId => text().nullable()();
  TextColumn get reviewerRole => text().nullable()();
  DateTimeColumn get reviewedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SyncQueueEntries extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payloadJson => text()();
  TextColumn get status => text()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get availableAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Ships,
    ShipParticulars,
    SurveyRecords,
    DraftReadings,
    DraftReadingObservations,
    DraftReadingReviewEvents,
    SyncQueueEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openDatabaseConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(draftReadingObservations);
        await m.createTable(draftReadingReviewEvents);
        // The new provenance fields are nullable/defaulted, so existing local
        // draft rows remain readable during migration.
        await m.addColumn(draftReadings, draftReadings.observationId);
        await m.addColumn(draftReadings, draftReadings.reviewEventId);
        await m.addColumn(draftReadings, draftReadings.confidence);
        await m.addColumn(draftReadings, draftReadings.isManualOverride);
      }
      // Databases from v1 create the observation table using the complete
      // current schema above. Only pre-existing v2/v3 tables need these columns.
      if (from >= 2 && from < 4) {
        await m.addColumn(
          draftReadingObservations,
          draftReadingObservations.extractionMetadataJson,
        );
      }
      if (from >= 2 && from < 3) {
        await m.addColumn(
          draftReadingObservations,
          draftReadingObservations.videoPath,
        );
      }
    },
  );
}
