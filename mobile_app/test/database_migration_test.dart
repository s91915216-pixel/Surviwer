import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/storage/local_database/app_database.dart';

void main() {
  for (final oldVersion in [1, 3]) {
    test(
      'upgrading v$oldVersion retains readings without adding duplicate columns',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'survey_migration_',
        );
        addTearDown(() => directory.delete(recursive: true));
        final file = File('${directory.path}/survey.sqlite');
        final initial = AppDatabase.forTesting(NativeDatabase(file));
        await initial
            .into(initial.draftReadings)
            .insert(
              DraftReadingsCompanion.insert(
                id: 'legacy:FP',
                surveyId: 'legacy',
                position: 'FP',
                reading: 1.234,
                capturedAt: DateTime.utc(2026),
              ),
            );
        if (oldVersion == 1) {
          await initial.customStatement(
            'DROP TABLE draft_reading_review_events',
          );
          await initial.customStatement(
            'DROP TABLE draft_reading_observations',
          );
          for (final column in [
            'observation_id',
            'review_event_id',
            'confidence',
            'is_manual_override',
          ]) {
            await initial.customStatement(
              'ALTER TABLE draft_readings DROP COLUMN $column',
            );
          }
        } else {
          await initial.customStatement(
            'ALTER TABLE draft_reading_observations DROP COLUMN extraction_metadata_json',
          );
        }
        await initial.customStatement('PRAGMA user_version=$oldVersion');
        await initial.close();
        final upgraded = AppDatabase.forTesting(NativeDatabase(file));
        try {
          final reading = await upgraded
              .select(upgraded.draftReadings)
              .getSingle();
          expect(reading.reading, 1.234);
          final fields = await upgraded
              .customSelect('PRAGMA table_info(draft_reading_observations)')
              .get();
          expect(
            fields.map((row) => row.read<String>('name')),
            containsAll(['video_path', 'extraction_metadata_json']),
          );
        } finally {
          await upgraded.close();
        }
      },
    );
  }
}
