import '../../domain/services/reconciliation.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_database/app_database.dart'
    show SurveyRecordsCompanion, SyncQueueEntriesCompanion;
import '../../../../core/storage/local_database/database_provider.dart';
import '../../../ships/domain/entities/ship.dart';
import '../../data/repositories/draft_reading_evidence_repository.dart';
import '../../domain/entities/draft_reading_evidence.dart';
import '../../domain/services/draft_ocr_service.dart';
import '../../domain/services/draft_survey_calculator.dart';

class StationReadingRecord {
  const StationReadingRecord({
    required this.stationCode,
    required this.stationName,
    required this.reading,
    required this.confidence,
    required this.capturedAt,
    this.imagePath,
    this.videoPath,
    this.imageSha256,
    this.rawOcrText,
    this.isManualOverride = false,
    this.observationId,
  });

  final String stationCode;
  final String stationName;
  final double reading;
  final int confidence;
  final DateTime capturedAt;
  final String? imagePath;
  final String? videoPath;
  final String? imageSha256;
  final String? rawOcrText;
  final bool isManualOverride;
  final String? observationId;
}

class ActiveSurveyState {
  const ActiveSurveyState({
    required this.surveyId,
    required this.ship,
    required this.surveyDate,
    required this.port,
    required this.surveyType,
    required this.alongsideSide,
    required this.density,
    required this.readings,
    this.hydrostaticTable = const [],
    this.blCargoMt,
    this.shoreScaleCargoMt,
    this.remarks = '',
    this.isSubmitting = false,
    this.isSyncedToServer = false,
    this.syncStatusMessage = 'Saved Locally • Ready to Sync',
  });

  final String surveyId;
  final Ship ship;
  final DateTime surveyDate;
  final String port;
  final String surveyType;
  final String alongsideSide;
  final double density;
  final double? blCargoMt;
  final double? shoreScaleCargoMt;
  final String remarks;
  final Map<String, StationReadingRecord> readings;
  final List<HydrostaticPoint> hydrostaticTable;
  final bool isSubmitting;
  final bool isSyncedToServer;
  final String syncStatusMessage;

  String get formattedDate => DateFormat('dd MMM yyyy').format(surveyDate);

  double? readingOrNull(String code) => readings[code]?.reading;

  double getReadingValue(String code) {
    final value = readingOrNull(code);
    if (value == null || !value.isFinite || value < 0 || value > 30) {
      throw StateError('Capture and verify $code before calculating.');
    }
    return value;
  }

  // The production calculator and server require six observed stations.
  List<String> get requiredStationCodes => const [
    'FP',
    'FS',
    'MP',
    'MS',
    'AP',
    'AS',
  ];
  bool get hasRequiredReadings => requiredStationCodes.every((code) {
    final value = readingOrNull(code);
    return value != null && value.isFinite && value >= 0 && value <= 30;
  });
  String? get validationError {
    if (!hasRequiredReadings)
      return 'Capture and verify all six draft stations.';
    if (ship.id.isEmpty) return 'Reselect a vessel registered on the server.';
    if (!ship.hasValidParticulars)
      return 'Vessel particulars are incomplete or invalid.';
    if (hydrostaticTable.length < 2)
      return 'A valid vessel hydrostatic table is required.';
    try {
      calculation;
    } catch (error) {
      return 'Cannot calculate: $error';
    }
    return null;
  }

  double get fp => getReadingValue('FP');
  double get fs => getReadingValue('FS');
  double get ap => getReadingValue('AP');
  double get asDraft => getReadingValue('AS');
  double get mp => getReadingValue('MP');
  double get ms => getReadingValue('MS');

  DraftSurveyCalculation get calculation {
    if (!hasRequiredReadings || !ship.hasValidParticulars || ship.id.isEmpty) {
      throw StateError(
        'Verified readings and valid server vessel particulars are required.',
      );
    }
    final profile = ShipHydrostaticProfile(
      lbp: ship.lbpM,
      lbm: ship.lbmM,
      lightShip: ship.lightshipMt,
      forwardMarkDistance: ship.forwardMarkDistanceM,
      midMarkDistance: ship.midMarkDistanceM,
      aftMarkDistance: ship.aftMarkDistanceM,
    );
    final table = hydrostaticTable;
    return DraftSurveyCalculator.calculate(
      readings: DraftSurveyReadings(
        forwardPort: fp,
        forwardStarboard: fs,
        midPort: mp,
        midStarboard: ms,
        aftPort: ap,
        aftStarboard: asDraft,
      ),
      profile: profile,
      hydrostaticTable: table,
      deductables: const [],
      density: density,
    );
  }

  double get draftSurveyCargoMt =>
      calculation.netDisplacement - ship.lightshipMt;

  double? get discrepancyMt =>
      Reconciliation.difference(draftSurveyCargoMt, blCargoMt);
  double? get discrepancyPct =>
      Reconciliation.percent(discrepancyMt, blCargoMt);
  double? get shoreDiscrepancyMt =>
      Reconciliation.difference(shoreScaleCargoMt, draftSurveyCargoMt);

  bool get isDiscrepancyOverLimit {
    final pct = discrepancyPct;
    return pct != null && pct.abs() > 0.5;
  }

  ActiveSurveyState copyWith({
    String? surveyId,
    Ship? ship,
    DateTime? surveyDate,
    String? port,
    String? surveyType,
    String? alongsideSide,
    double? density,
    double? blCargoMt,
    bool clearBlCargo = false,
    double? shoreScaleCargoMt,
    bool clearShoreCargo = false,
    String? remarks,
    Map<String, StationReadingRecord>? readings,
    List<HydrostaticPoint>? hydrostaticTable,
    bool? isSubmitting,
    bool? isSyncedToServer,
    String? syncStatusMessage,
  }) {
    return ActiveSurveyState(
      surveyId: surveyId ?? this.surveyId,
      ship: ship ?? this.ship,
      surveyDate: surveyDate ?? this.surveyDate,
      port: port ?? this.port,
      surveyType: surveyType ?? this.surveyType,
      alongsideSide: alongsideSide ?? this.alongsideSide,
      density: density ?? this.density,
      blCargoMt: clearBlCargo ? null : (blCargoMt ?? this.blCargoMt),
      shoreScaleCargoMt: clearShoreCargo
          ? null
          : (shoreScaleCargoMt ?? this.shoreScaleCargoMt),
      remarks: remarks ?? this.remarks,
      readings: readings ?? this.readings,
      hydrostaticTable: hydrostaticTable ?? this.hydrostaticTable,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSyncedToServer: isSyncedToServer ?? this.isSyncedToServer,
      syncStatusMessage: syncStatusMessage ?? this.syncStatusMessage,
    );
  }
}

final draftOcrServiceProvider = Provider<DraftOcrService>(
  (ref) => const DraftOcrService(),
);

final draftEvidenceRepositoryProvider =
    Provider<DraftReadingEvidenceRepository>(
      (ref) => DraftReadingEvidenceRepository(ref.watch(appDatabaseProvider)),
    );

final activeSurveyProvider =
    NotifierProvider<ActiveSurveyNotifier, ActiveSurveyState>(
      ActiveSurveyNotifier.new,
    );

final savedCaptureDraftsProvider = StreamProvider((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.surveyRecords)
        ..where((row) => row.status.equals('capturing'))
        ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
      .watch();
});

class ActiveSurveyNotifier extends Notifier<ActiveSurveyState> {
  Map<String, dynamic> _capturePayload(ActiveSurveyState draft) => {
    'id': draft.surveyId,
    'ship_name': draft.ship.name,
    'imo': draft.ship.imo,
    'survey_date': draft.surveyDate.toIso8601String(),
    'survey_type': draft.surveyType,
    'port': draft.port,
    'capture_checkpoint': {
      'version': 1,
      'ship': draft.ship.toJson(),
      'alongside_side': draft.alongsideSide,
      'density': draft.density,
      'bl_cargo_mt': draft.blCargoMt,
      'shore_scale_cargo_mt': draft.shoreScaleCargoMt,
      'remarks': draft.remarks,
      'hydrostatic_table': draft.hydrostaticTable
          .map(
            (p) => {
              'draft': p.draft,
              'displacement': p.displacement,
              'lcf': p.lcf,
              'tpc': p.tpc,
              'mctc': p.mctc,
            },
          )
          .toList(),
      'readings': draft.readings.map(
        (code, r) => MapEntry(code, {
          'station_name': r.stationName,
          'reading': r.reading,
          'confidence': r.confidence,
          'captured_at': r.capturedAt.toIso8601String(),
          'image_path': r.imagePath,
          'video_path': r.videoPath,
          'image_sha256': r.imageSha256,
          'raw_ocr_text': r.rawOcrText,
          'is_manual_override': r.isManualOverride,
          'observation_id': r.observationId,
        }),
      ),
    },
  };

  Future<void> _saveCapture(ActiveSurveyState draft) async {
    if (draft.ship.id.isEmpty || !draft.ship.hasValidParticulars) {
      throw StateError('Select a registered vessel before saving readings.');
    }
    final db = ref.read(appDatabaseProvider);
    await db.transaction(() async {
      final previous = await (db.select(
        db.surveyRecords,
      )..where((r) => r.id.equals(draft.surveyId))).getSingleOrNull();
      if (previous != null && previous.status != 'capturing') {
        throw StateError(
          'This survey has already been saved for submission. Start a new survey.',
        );
      }
      await db
          .into(db.surveyRecords)
          .insertOnConflictUpdate(
            SurveyRecordsCompanion.insert(
              id: draft.surveyId,
              shipId: draft.ship.id,
              status: 'capturing',
              payloadJson: jsonEncode(_capturePayload(draft)),
              updatedAt: DateTime.now().toUtc(),
            ),
          );
    });
  }

  Future<void> resumeCapture(String surveyId) async {
    final db = ref.read(appDatabaseProvider);
    final row =
        await (db.select(db.surveyRecords)..where(
              (r) => r.id.equals(surveyId) & r.status.equals('capturing'),
            ))
            .getSingleOrNull();
    if (row == null)
      throw StateError('This saved draft is no longer available.');
    final p = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    final c = p['capture_checkpoint'] as Map<String, dynamic>;
    if (c['version'] != 1) throw StateError('Unsupported saved draft format.');
    final ship = Ship.fromJson(c['ship'] as Map<String, dynamic>);
    if (!ship.hasValidParticulars ||
        ship.id != row.shipId ||
        p['id'] != row.id) {
      throw StateError(
        'Saved vessel details are incomplete. The draft has been retained.',
      );
    }
    final readings = (c['readings'] as Map<String, dynamic>).map((code, raw) {
      final r = raw as Map<String, dynamic>;
      final value = (r['reading'] as num).toDouble();
      if (!const ['FP', 'FS', 'MP', 'MS', 'AP', 'AS'].contains(code) ||
          !value.isFinite ||
          value < 0 ||
          value > 30) {
        throw StateError(
          'Invalid saved station reading. The draft has been retained.',
        );
      }
      return MapEntry(
        code,
        StationReadingRecord(
          stationCode: code,
          stationName: r['station_name'] as String,
          reading: value,
          confidence: r['confidence'] as int,
          capturedAt: DateTime.parse(r['captured_at'] as String),
          imagePath: r['image_path'] as String?,
          videoPath: r['video_path'] as String?,
          imageSha256: r['image_sha256'] as String?,
          rawOcrText: r['raw_ocr_text'] as String?,
          isManualOverride: r['is_manual_override'] == true,
          observationId: r['observation_id'] as String?,
        ),
      );
    });
    final restored = ActiveSurveyState(
      surveyId: row.id,
      ship: ship,
      surveyDate: DateTime.parse(p['survey_date'] as String),
      port: p['port'] as String,
      surveyType: p['survey_type'] as String,
      alongsideSide: c['alongside_side'] as String,
      density: (c['density'] as num).toDouble(),
      blCargoMt: (c['bl_cargo_mt'] as num?)?.toDouble(),
      shoreScaleCargoMt: (c['shore_scale_cargo_mt'] as num?)?.toDouble(),
      remarks: c['remarks'] as String,
      readings: readings,
      hydrostaticTable: (c['hydrostatic_table'] as List).map((raw) {
        final h = raw as Map<String, dynamic>;
        return HydrostaticPoint(
          draft: (h['draft'] as num).toDouble(),
          displacement: (h['displacement'] as num).toDouble(),
          lcf: (h['lcf'] as num).toDouble(),
          tpc: (h['tpc'] as num).toDouble(),
          mctc: (h['mctc'] as num).toDouble(),
        );
      }).toList(),
      syncStatusMessage: 'Saved draft restored from this device',
    );
    if (!restored.density.isFinite ||
        restored.density < 0.5 ||
        restored.density > 2) {
      throw StateError(
        'Invalid saved water density. The draft has been retained.',
      );
    }
    state = restored;
  }

  String _generateSurveyId(DateTime now) =>
      'SUR-${DateFormat('yyyy-MMdd-HHmmss').format(now)}-${(now.millisecond % 900 + 100)}';

  @override
  ActiveSurveyState build() {
    final now = DateTime.now();
    return ActiveSurveyState(
      surveyId: _generateSurveyId(now),
      ship: Ship.sample,
      surveyDate: now,
      port: 'Mumbai Port',
      surveyType: 'Draft Survey',
      alongsideSide: 'port',
      density: 1.025,
      readings: const {},
    );
  }

  void selectShip(Ship ship, {List<HydrostaticPoint>? hydrostaticTable}) {
    final now = DateTime.now();
    state = state.copyWith(
      surveyId: _generateSurveyId(now),
      ship: ship,
      surveyDate: now,
      readings: const {},
      clearBlCargo: true,
      clearShoreCargo: true,
      remarks: '',
      isSyncedToServer: false,
      syncStatusMessage: 'Saved Locally • Ready to Sync',
      hydrostaticTable: hydrostaticTable ?? const [],
    );
  }

  bool _syncRunning = false;
  Future<int> syncPendingSurveys() async {
    if (_syncRunning) return 0;
    _syncRunning = true;
    try {
      final db = ref.read(appDatabaseProvider);
      var syncedCount = 0;
      for (final entityType in const [
        'survey',
        'draft_reading_observation',
        'draft_reading_review',
      ]) {
        final pending =
            await (db.select(db.syncQueueEntries)
                  ..where(
                    (row) =>
                        row.entityType.equals(entityType) &
                        row.availableAt.isSmallerOrEqualValue(
                          DateTime.now().toUtc(),
                        ),
                  )
                  ..orderBy([(row) => OrderingTerm(expression: row.createdAt)]))
                .get();
        for (final entry in pending) {
          try {
            final payload =
                jsonDecode(entry.payloadJson) as Map<String, dynamic>;
            final api = ref.read(apiClientProvider);
            if (entityType != 'survey') {
              final parentId = payload['survey_id']?.toString();
              if (parentId != null) {
                final parent = await (db.select(
                  db.surveyRecords,
                )..where((r) => r.id.equals(parentId))).getSingleOrNull();
                // Unfinished captures stay local until their complete parent survey is queued.
                if (parent?.status == 'capturing') continue;
              }
            }
            if (entityType == 'survey') {
              await _pushSurveyPayload(payload);
            } else if (entityType == 'draft_reading_observation') {
              Future<void> checkpoint() async {
                await (db.update(
                  db.syncQueueEntries,
                )..where((row) => row.id.equals(entry.id))).write(
                  SyncQueueEntriesCompanion(
                    payloadJson: Value(jsonEncode(payload)),
                  ),
                );
              }

              if (payload['_json_synced'] != true) {
                final jsonPayload = Map<String, dynamic>.from(payload)
                  ..remove('image_path')
                  ..remove('video_path')
                  ..removeWhere((key, value) => key.startsWith('_'));
                await api.post<dynamic>(
                  '/api/v1/sync/draft-reading-observations',
                  data: jsonPayload,
                );
                payload['_json_synced'] = true;
                await checkpoint();
              }
              for (final key in ['image_path', 'video_path']) {
                final filePath = payload[key]?.toString();
                final flag = '_${key}_synced';
                if (filePath == null ||
                    filePath.isEmpty ||
                    payload[flag] == true)
                  continue;
                if (!await File(filePath).exists())
                  throw StateError(
                    'Evidence file is missing. Restore the retained original and retry. JSON evidence remains on the server.',
                  );
                final surveyId = Uri.encodeComponent(
                  payload['survey_id'].toString(),
                );
                final observationId = Uri.encodeComponent(
                  payload['id'].toString(),
                );
                await api.postMultipart<dynamic>(
                  '/api/v1/surveys/$surveyId/observations/$observationId/media',
                  filePath: filePath,
                );
                payload[flag] = true;
                await checkpoint();
              }
            } else {
              await api.post<dynamic>(
                '/api/v1/sync/draft-reading-reviews',
                data: payload,
              );
            }
            await (db.delete(
              db.syncQueueEntries,
            )..where((row) => row.id.equals(entry.id))).go();
            if (entityType == 'survey') {
              await (db.update(
                db.surveyRecords,
              )..where((row) => row.id.equals(entry.entityId))).write(
                const SurveyRecordsCompanion(status: Value('submitted')),
              );
              syncedCount++;
            }
          } catch (error) {
            final attempts = entry.attemptCount + 1;
            await (db.update(
              db.syncQueueEntries,
            )..where((row) => row.id.equals(entry.id))).write(
              SyncQueueEntriesCompanion(
                attemptCount: Value(attempts),
                lastError: Value(error.toString()),
                availableAt: Value(
                  DateTime.now().toUtc().add(
                    Duration(
                      seconds: math.min(
                        3600,
                        5 * math.pow(2, math.min(attempts, 10)).toInt(),
                      ),
                    ),
                  ),
                ),
              ),
            );
            state = state.copyWith(syncStatusMessage: 'Sync pending: $error');
          }
        }
      }
      return syncedCount;
    } finally {
      _syncRunning = false;
    }
  }

  Future<void> updateDetails({
    DateTime? surveyDate,
    String? port,
    String? surveyType,
    String? alongsideSide,
    double? density,
    double? blCargoMt,
    bool clearBlCargo = false,
    double? shoreScaleCargoMt,
    bool clearShoreCargo = false,
    String? remarks,
  }) async {
    for (final value in [blCargoMt, shoreScaleCargoMt]) {
      if (value != null && (!value.isFinite || value < 0))
        throw ArgumentError(
          'Cargo quantities must be finite and non-negative.',
        );
    }
    if (density != null && (!density.isFinite || density < 0.5 || density > 2))
      throw ArgumentError('Invalid water density.');
    final updated = state.copyWith(
      surveyDate: surveyDate,
      port: port,
      surveyType: surveyType,
      alongsideSide: alongsideSide,
      density: density,
      blCargoMt: blCargoMt,
      clearBlCargo: clearBlCargo,
      shoreScaleCargoMt: shoreScaleCargoMt,
      clearShoreCargo: clearShoreCargo,
      remarks: remarks,
    );
    await _saveCapture(updated);
    state = updated;
  }

  Future<void> saveStationReading({
    required String stationCode,
    required String stationName,
    required double reading,
    required int confidence,
    String? imagePath,
    String? videoPath,
    String? imageSha256,
    String? rawOcrText,
    double? suggestedReading,
    List<double> sampleReadings = const [],
    Map<String, dynamic> extractionMetadata = const {},
    required bool isManualOverride,
    String? correctionReason,
  }) async {
    final draft = state;
    if (isManualOverride && (correctionReason?.trim().length ?? 0) < 3) {
      throw ArgumentError(
        'A reason is required for manual entry or correction.',
      );
    }
    if (!state.requiredStationCodes.contains(stationCode) ||
        !reading.isFinite ||
        reading < 0 ||
        reading > 30)
      throw ArgumentError('Invalid station or reading.');
    final now = DateTime.now();
    final observationId =
        '${draft.surveyId}:$stationCode:${now.microsecondsSinceEpoch}';
    final repo = ref.read(draftEvidenceRepositoryProvider);
    imagePath = await repo.retainMedia(
      imagePath,
      '${draft.surveyId}_${stationCode}_${now.microsecondsSinceEpoch}_image',
    );
    videoPath = await repo.retainMedia(
      videoPath,
      '${draft.surveyId}_${stationCode}_${now.microsecondsSinceEpoch}_video',
    );
    final updated = Map<String, StationReadingRecord>.from(draft.readings);
    updated[stationCode] = StationReadingRecord(
      stationCode: stationCode,
      stationName: stationName,
      reading: reading,
      confidence: confidence,
      capturedAt: now,
      imagePath: imagePath,
      videoPath: videoPath,
      imageSha256: imageSha256,
      rawOcrText: rawOcrText,
      isManualOverride: isManualOverride,
      observationId: observationId,
    );

    try {
      await ref.read(appDatabaseProvider).transaction(() async {
        final finalObservationId = observationId;
        await repo.recordObservation(
          DraftReadingObservation(
            id: finalObservationId,
            surveyId: draft.surveyId,
            station: stationCode,
            capturedAt: now,
            imagePath: imagePath,
            videoPath: videoPath,
            imageSha256: imageSha256,
            rawOcrText: rawOcrText,
            suggestedReading: suggestedReading,
            confidence: confidence.toDouble(),
            modelVersion: 'mlkit-latin-v2-roi',
            extractionMetadata: extractionMetadata,
            source: imagePath != null ? 'camera' : 'manual',
          ),
        );
        await repo.recordReview(
          DraftReadingReview(
            id: 'rev:$finalObservationId',
            observationId: finalObservationId,
            surveyId: draft.surveyId,
            station: stationCode,
            action: isManualOverride
                ? DraftReadingReviewAction.corrected
                : DraftReadingReviewAction.accepted,
            reviewedAt: now,
            reviewedReading: reading,
            correctionReason: isManualOverride ? correctionReason : null,
          ),
        );
        await _saveCapture(draft.copyWith(readings: updated));
      });
      if (state.surveyId == draft.surveyId) {
        state = state.copyWith(readings: updated);
      }
    } catch (error) {
      state = state.copyWith(
        syncStatusMessage: 'Evidence could not be saved: $error',
      );
      rethrow;
    }
  }

  Future<void> submitSurvey() async {
    if (state.isSubmitting) return;
    final invalid = state.validationError;
    if (invalid != null) {
      throw StateError(invalid);
    }
    final calc = state.calculation;
    state = state.copyWith(isSubmitting: true);
    final payload = <String, dynamic>{
      'id': state.surveyId,
      'vessel_id': state.ship.id,
      'ship_name': state.ship.name,
      'imo': state.ship.imo,
      'port': state.port,
      'survey_type': state.surveyType,
      'alongside_side': state.alongsideSide,
      'survey_date': DateFormat('yyyy-MM-dd').format(state.surveyDate),
      'density': state.density,
      'bl_cargo_mt': state.blCargoMt,
      'shore_scale_cargo_mt': state.shoreScaleCargoMt,
      'draft_survey_cargo_mt': state.draftSurveyCargoMt,
      'mean_draft_m': calc.quarterMeanDraft,
      'final_displacement_mt': calc.finalDisplacement,
      'remarks': state.remarks,
      'readings': state.readings.map(
        (code, record) => MapEntry(code, record.reading),
      ),
      'station_observations': state.readings.map(
        (code, record) => MapEntry(code, {
          'observation_id': record.observationId,
          'source': record.isManualOverride
              ? 'surveyor_corrected'
              : 'surveyor_accepted',
          'model_version': 'mlkit-latin-v2-roi',
          'captured_at': record.capturedAt.toUtc().toIso8601String(),
        }),
      ),
      'calculation_provenance': {
        'vessel_id': state.ship.id,
        'imo': state.ship.imo,
        'lbp_m': state.ship.lbpM,
        'lbm_m': state.ship.lbmM,
        'lightship_mt': state.ship.lightshipMt,
        'forward_mark_distance_m': state.ship.forwardMarkDistanceM,
        'mid_mark_distance_m': state.ship.midMarkDistanceM,
        'aft_mark_distance_m': state.ship.aftMarkDistanceM,
        'hydrostatic_table': state.hydrostaticTable
            .map(
              (p) => {
                'draft_m': p.draft,
                'displacement_mt': p.displacement,
                'lcf_m': p.lcf,
                'tpc_mt_per_cm': p.tpc,
                'mtc_mt_m': p.mctc,
              },
            )
            .toList(),
      },
    };

    try {
      final db = ref.read(appDatabaseProvider);
      await db.transaction(() async {
        await db
            .into(db.surveyRecords)
            .insertOnConflictUpdate(
              SurveyRecordsCompanion.insert(
                id: state.surveyId,
                shipId: state.ship.id,
                status: 'pending_sync',
                payloadJson: jsonEncode(payload),
                updatedAt: DateTime.now().toUtc(),
              ),
            );
        await db
            .into(db.syncQueueEntries)
            .insertOnConflictUpdate(
              SyncQueueEntriesCompanion.insert(
                id: 'survey:${state.surveyId}',
                entityType: 'survey',
                entityId: state.surveyId,
                operation: 'upsert',
                payloadJson: jsonEncode(payload),
                status: 'pending',
                availableAt: DateTime.now().toUtc(),
                createdAt: DateTime.now().toUtc(),
              ),
            );
      });
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        syncStatusMessage: 'Local save failed. Retry: $error',
      );
      rethrow;
    }

    var synced = false;
    var message = 'Saved Offline • Ready to Sync';

    try {
      await _pushSurveyPayload(payload);
      final db = ref.read(appDatabaseProvider);
      await (db.delete(
        db.syncQueueEntries,
      )..where((row) => row.id.equals('survey:${state.surveyId}'))).go();
      synced = true;
      message = 'Synced with Live Server';
    } catch (error) {
      synced = false;
      if (error is ApiException && error.statusCode != null) {
        message = 'Sync Failed (${error.statusCode}): ${error.message}';
      } else {
        message = 'Saved Offline • Queued for Server Sync';
      }
    }

    try {
      if (synced) {
        final db = ref.read(appDatabaseProvider);
        await (db.update(db.surveyRecords)
              ..where((row) => row.id.equals(state.surveyId)))
            .write(const SurveyRecordsCompanion(status: Value('submitted')));
        await syncPendingSurveys();
        final outstanding = await (db.select(
          db.syncQueueEntries,
        )..where((row) => row.payloadJson.like('%${state.surveyId}%'))).get();
        if (outstanding.isNotEmpty) {
          synced = false;
          message =
              'Survey saved on server; ${outstanding.length} evidence/review record(s) still pending. Open Pending synchronization.';
        }
      }
    } catch (error) {
      synced = false;
      message = 'Survey saved; synchronization needs review: $error';
    } finally {
      state = state.copyWith(
        isSubmitting: false,
        isSyncedToServer: synced,
        syncStatusMessage: message,
      );
    }
  }

  Future<void> _pushSurveyPayload(Map<String, dynamic> payload) async {
    final api = ref.read(apiClientProvider);
    String? vesselId = payload['vessel_id']?.toString();
    if (vesselId == null || vesselId.isEmpty) {
      throw StateError('Reselect a vessel registered on the server.');
    }
    final vesselResponse = await api.get<Map<String, dynamic>>(
      '/api/v1/vessels/$vesselId',
    );
    final vessel = vesselResponse.data?['vessel'] as Map<String, dynamic>?;
    if (vessel == null ||
        vessel['imo_number']?.toString() != payload['imo']?.toString()) {
      throw StateError(
        'Vessel identity changed. Reselect the vessel before submitting.',
      );
    }

    final surveyId = payload['id'] as String;
    await api.post<dynamic>(
      '/api/v1/surveys',
      data: {
        'id': surveyId,
        'vessel_id': vesselId,
        'survey_date': payload['survey_date'],
        'port': payload['port'],
        'survey_type': payload['survey_type'],
        'payload': {
          'alongside_side': payload['alongside_side'],
          'calculation_provenance': payload['calculation_provenance'],
          'station_observations': payload['station_observations'],
        },
        'bl_cargo_mt': payload['bl_cargo_mt'],
        'shore_scale_cargo_mt': payload['shore_scale_cargo_mt'],
        'remarks': payload['remarks'],
        'status': 'draft',
      },
    );

    await api.post<dynamic>(
      '/api/v1/surveys/$surveyId/calculate',
      data: {'readings': payload['readings'], 'density': payload['density']},
    );

    await api.post<dynamic>('/api/v1/surveys/$surveyId/submit');
  }
}
