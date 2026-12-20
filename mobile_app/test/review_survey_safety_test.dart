import 'dart:convert';
import 'package:dio/dio.dart' show Response, RequestOptions;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/core/storage/local_database/app_database.dart'
    hide Ship;
import 'package:surviwer/core/storage/local_database/database_provider.dart';
import 'package:surviwer/core/errors/app_exception.dart';
import 'package:surviwer/features/draft_survey/presentation/providers/active_survey_provider.dart';
import 'package:surviwer/features/ships/domain/entities/ship.dart';

class _UnavailableApi implements ApiClient {
  @override
  Future<Response<T>> post<T>(String path, {Object? data}) async =>
      throw const ApiException('Server unavailable', statusCode: 503);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _JsonAckApi implements ApiClient {
  int jsonPosts = 0;
  @override
  Future<Response<T>> post<T>(String path, {Object? data}) async {
    jsonPosts++;
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'missing observations remain null and prevent calculation/submission',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final state = container.read(activeSurveyProvider);
      expect(state.readingOrNull('FP'), isNull);
      expect(state.hasRequiredReadings, isFalse);
      expect(() => state.calculation, throwsStateError);
      await expectLater(
        container.read(activeSurveyProvider.notifier).submitSurvey(),
        throwsStateError,
      );
    },
  );
  test('invalid API particulars never acquire production defaults', () {
    final ship = Ship.fromJson({
      'id': 'ship',
      'name': 'Ship',
      'imo_number': '1',
    });
    expect(ship.hasValidParticulars, isFalse);
    expect(ship.lbpM.isNaN, isTrue);
    expect(ship.lightshipMt.isNaN, isTrue);
    expect(ship.length, '—');
  });
  test('ship display preserves the meaning of supplied measurements', () {
    final ship = Ship.fromJson({
      'id': 'ship',
      'name': 'Ship',
      'lbp_m': 180,
      'max_draft_m': 9.5,
      'lightship_mt': 7100,
    });
    expect(ship.length, '—'); // LBP is not LOA.
    expect(ship.maxDraft, '9.5 m');
    expect(ship.lightship, '7100 MT');
  });
  test(
    'failed evidence sync persists retry count, error, backoff and payload',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          apiClientProvider.overrideWithValue(_UnavailableApi()),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });
      await db
          .into(db.syncQueueEntries)
          .insert(
            SyncQueueEntriesCompanion.insert(
              id: 'observation:test',
              entityType: 'draft_reading_observation',
              entityId: 'test',
              operation: 'create',
              payloadJson: jsonEncode({
                'id': 'test',
                'survey_id': 'survey',
                'station': 'FP',
              }),
              status: 'pending',
              availableAt: DateTime.now().toUtc(),
              createdAt: DateTime.now().toUtc(),
            ),
          );
      await container.read(activeSurveyProvider.notifier).syncPendingSurveys();
      final row = await db.select(db.syncQueueEntries).getSingle();
      expect(row.attemptCount, 1);
      expect(row.lastError, contains('Server unavailable'));
      expect(row.availableAt.isAfter(DateTime.now().toUtc()), isTrue);
      expect(jsonDecode(row.payloadJson)['id'], 'test');
      await container.read(activeSurveyProvider.notifier).syncPendingSurveys();
      expect(
        (await db.select(db.syncQueueEntries).getSingle()).attemptCount,
        1,
      );
    },
  );
  test('survey and queue persist atomically on database error', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await expectLater(
      db.transaction(() async {
        await db
            .into(db.surveyRecords)
            .insert(
              SurveyRecordsCompanion.insert(
                id: 'survey',
                shipId: 'ship',
                status: 'pending_sync',
                payloadJson: '{}',
                updatedAt: DateTime.now(),
              ),
            );
        throw StateError('Queue write failed');
      }),
      throwsStateError,
    );
    expect(await db.select(db.surveyRecords).get(), isEmpty);
  });
  test(
    'acknowledged JSON is retained independently when evidence media is missing',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final api = _JsonAckApi();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          apiClientProvider.overrideWithValue(api),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });
      await db
          .into(db.syncQueueEntries)
          .insert(
            SyncQueueEntriesCompanion.insert(
              id: 'media-test',
              entityType: 'draft_reading_observation',
              entityId: 'media',
              operation: 'create',
              payloadJson: jsonEncode({
                'id': 'media',
                'survey_id': 'survey',
                'image_path': 'missing-review-evidence.jpg',
              }),
              status: 'pending',
              availableAt: DateTime.now().toUtc(),
              createdAt: DateTime.now().toUtc(),
            ),
          );
      await container.read(activeSurveyProvider.notifier).syncPendingSurveys();
      var row = await db.select(db.syncQueueEntries).getSingle();
      expect(jsonDecode(row.payloadJson)['_json_synced'], true);
      expect(row.lastError, contains('Evidence file is missing'));
      await db
          .update(db.syncQueueEntries)
          .write(
            SyncQueueEntriesCompanion(
              availableAt: Value(DateTime.now().toUtc()),
            ),
          );
      await container.read(activeSurveyProvider.notifier).syncPendingSurveys();
      row = await db.select(db.syncQueueEntries).getSingle();
      expect(api.jsonPosts, 1);
      expect(row.attemptCount, 2);
    },
  );
}
