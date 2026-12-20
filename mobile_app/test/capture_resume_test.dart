import 'dart:io';
import 'package:drift/drift.dart' show Value;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/storage/local_database/app_database.dart'
    hide Ship;
import 'package:surviwer/core/storage/local_database/database_provider.dart';
import 'package:surviwer/features/draft_survey/domain/services/draft_survey_calculator.dart';
import 'package:surviwer/features/draft_survey/presentation/providers/active_survey_provider.dart';
import 'package:surviwer/features/ships/domain/entities/ship.dart';

const ship = Ship(
  id: 'qa-vessel',
  name: 'QA vessel',
  imo: 'QA-ONLY',
  alignment: Alignment.topCenter,
  lbpM: 95,
  lbmM: 95,
  lightshipMt: 1000,
  forwardMarkDistanceM: 0,
  midMarkDistanceM: 0,
  aftMarkDistanceM: 0,
);
const table = [
  HydrostaticPoint(draft: 1, displacement: 2000, lcf: 0, tpc: 20, mctc: 100),
  HydrostaticPoint(draft: 10, displacement: 20000, lcf: 0, tpc: 20, mctc: 100),
];

void main() {
  test(
    'partial draft resumes from disk with its station audit and queue intact',
    () async {
      final directory = await Directory.systemTemp.createTemp('survey-resume-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/survey.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      var container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      final writer = container.read(activeSurveyProvider.notifier);
      writer.selectShip(ship, hydrostaticTable: table);
      await writer.updateDetails(
        port: 'QA PORT',
        density: 1.025,
        blCargoMt: 0,
        remarks: 'QA only',
      );
      await writer.saveStationReading(
        stationCode: 'FP',
        stationName: 'Forward Port',
        reading: 0,
        confidence: 0,
        isManualOverride: true,
        correctionReason: 'QA zero reading',
      );
      final before = container.read(activeSurveyProvider);
      final id = before.surveyId;
      expect(
        (await db.select(db.surveyRecords).getSingle()).status,
        'capturing',
      );
      expect(await writer.syncPendingSurveys(), 0);
      expect(
        (await db.select(db.syncQueueEntries).get()).every(
          (r) => r.attemptCount == 0,
        ),
        isTrue,
      );
      await db
          .update(db.surveyRecords)
          .write(const SurveyRecordsCompanion(status: Value('pending_sync')));
      await expectLater(
        writer.saveStationReading(
          stationCode: 'FS',
          stationName: 'Forward Starboard',
          reading: 1,
          confidence: 0,
          isManualOverride: true,
          correctionReason: 'QA rollback',
        ),
        throwsStateError,
      );
      expect(await db.select(db.draftReadingObservations).get(), hasLength(1));
      expect(await db.select(db.draftReadingReviewEvents).get(), hasLength(1));
      expect(await db.select(db.syncQueueEntries).get(), hasLength(2));
      expect(container.read(activeSurveyProvider).readingOrNull('FS'), isNull);
      await db
          .update(db.surveyRecords)
          .write(const SurveyRecordsCompanion(status: Value('capturing')));
      container.dispose();
      await db.close();

      db = AppDatabase.forTesting(NativeDatabase(file));
      container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });
      await container.read(activeSurveyProvider.notifier).resumeCapture(id);
      final restored = container.read(activeSurveyProvider);
      expect(restored.surveyId, id);
      expect(restored.ship.id, ship.id);
      expect(restored.port, 'QA PORT');
      expect(restored.blCargoMt, 0);
      expect(restored.readingOrNull('FP'), 0);
      expect(restored.readingOrNull('FS'), isNull);
      expect(
        restored.readings['FP']!.observationId,
        before.readings['FP']!.observationId,
      );
      expect(restored.hydrostaticTable.length, 2);
      expect(() => restored.calculation, throwsStateError);
      expect(await db.select(db.draftReadingObservations).get(), hasLength(1));
      expect(await db.select(db.draftReadingReviewEvents).get(), hasLength(1));
      expect(await db.select(db.syncQueueEntries).get(), hasLength(2));
    },
  );
}
