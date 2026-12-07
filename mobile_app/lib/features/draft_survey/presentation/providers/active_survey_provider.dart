import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart' show OrderingTerm;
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

  double getReadingValue(String code, {double fallback = 9.40}) {
    final direct = readings[code]?.reading;
    if (direct != null) return direct;
    if (code == 'FP') {
      final fs = readings['FS']?.reading;
      if (fs != null) return fs;
    }
    if (code == 'FS') {
      final fp = readings['FP']?.reading;
      if (fp != null) return fp;
    }
    if (code == 'AP') {
      final asVal = readings['AS']?.reading;
      if (asVal != null) return asVal;
    }
    if (code == 'AS') {
      final ap = readings['AP']?.reading;
      if (ap != null) return ap;
    }
    if (code == 'MP') {
      final fp = readings['FP']?.reading;
      final ap = readings['AP']?.reading;
      if (fp != null && ap != null) return (fp + ap) / 2;
    }
    if (code == 'MS') {
      final fs = readings['FS']?.reading;
      final asVal = readings['AS']?.reading;
      if (fs != null && asVal != null) return (fs + asVal) / 2;
    }
    return fallback;
  }

  List<String> get requiredStationCodes => alongsideSide == 'starboard'
      ? const ['FS', 'MS', 'AS', 'MP']
      : const ['FP', 'MP', 'AP', 'MS'];

  bool get hasRequiredReadings =>
      requiredStationCodes.every(readings.containsKey);

  double get fp => getReadingValue('FP', fallback: 9.40);
  double get fs => getReadingValue('FS', fallback: 9.42);
  double get ap => getReadingValue('AP', fallback: 9.55);
  double get asDraft => getReadingValue('AS', fallback: 9.58);
  double get mp => getReadingValue('MP', fallback: (fp + ap) / 2);
  double get ms => getReadingValue('MS', fallback: (fs + asDraft) / 2);

  static const ShipHydrostaticProfile defaultProfile = ShipHydrostaticProfile(
    lbp: 222.0,
    lbm: 222.0,
    lightShip: 7100.0,
    forwardMarkDistance: 1.5,
    midMarkDistance: 0.0,
    aftMarkDistance: -1.5,
  );

  static final List<HydrostaticPoint> defaultHydrostaticTable = List.generate(
    29,
    (index) {
      final draft = 2.0 + (index * 0.5);
      final disp = 12000.0 + (draft - 2.0) * 8050.0;
      return HydrostaticPoint(
        draft: draft,
        displacement: disp,
        lcf: -1.8 + (draft * 0.06),
        tpc: 52.0 + (draft * 1.4),
        mctc: 740.0 + (draft * 26.0),
      );
    },
  );

  DraftSurveyCalculation get calculation {
    final profile = ShipHydrostaticProfile(
      lbp: ship.lbpM,
      lbm: ship.lbmM,
      lightShip: ship.lightshipMt,
      forwardMarkDistance: ship.forwardMarkDistanceM,
      midMarkDistance: ship.midMarkDistanceM,
      aftMarkDistance: ship.aftMarkDistanceM,
    );
    final table = hydrostaticTable.length >= 2
        ? hydrostaticTable
        : defaultHydrostaticTable;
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
      math.max(0, calculation.netDisplacement - ship.lightshipMt);

  double? get discrepancyMt {
    if (blCargoMt == null || blCargoMt == 0) return null;
    return draftSurveyCargoMt - blCargoMt!;
  }

  double? get discrepancyPct {
    if (blCargoMt == null || blCargoMt == 0) return null;
    return ((draftSurveyCargoMt - blCargoMt!) / blCargoMt!) * 100.0;
  }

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

class ActiveSurveyNotifier extends Notifier<ActiveSurveyState> {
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

  Future<int> syncPendingSurveys() async {
    final db = ref.read(appDatabaseProvider);
    var syncedCount = 0;
    for (final entityType in const [
      'survey',
      'draft_reading_observation',
      'draft_reading_review',
    ]) {
      final pending =
          await (db.select(db.syncQueueEntries)
                ..where((row) => row.entityType.equals(entityType))
                ..orderBy([(row) => OrderingTerm(expression: row.createdAt)]))
              .get();
      for (final entry in pending) {
        try {
          final payload = jsonDecode(entry.payloadJson) as Map<String, dynamic>;
          final api = ref.read(apiClientProvider);
          if (entityType == 'survey') {
            await _pushSurveyPayload(payload);
          } else if (entityType == 'draft_reading_observation') {
            await api.post<dynamic>(
              '/api/v1/sync/draft-reading-observations',
              data: payload,
            );
            final imagePath = payload['image_path']?.toString();
            final videoPath = payload['video_path']?.toString();
            final surveyId = payload['survey_id']?.toString();
            final observationId = payload['id']?.toString();
            if (imagePath != null &&
                imagePath.isNotEmpty &&
                surveyId != null &&
                observationId != null &&
                await File(imagePath).exists()) {
              await api.postMultipart<dynamic>(
                '/api/v1/surveys/$surveyId/observations/$observationId/media',
                filePath: imagePath,
              );
            }
            if (videoPath != null &&
                videoPath.isNotEmpty &&
                surveyId != null &&
                observationId != null &&
                await File(videoPath).exists()) {
              await api.postMultipart<dynamic>(
                '/api/v1/surveys/$surveyId/observations/$observationId/media',
                filePath: videoPath,
              );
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
            syncedCount++;
          }
        } catch (_) {}
      }
    }
    return syncedCount;
  }

  void updateDetails({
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
  }) {
    state = state.copyWith(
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
    required bool isManualOverride,
  }) async {
    final now = DateTime.now();
    final updated = Map<String, StationReadingRecord>.from(state.readings);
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
    );
    state = state.copyWith(readings: updated);

    try {
      final repo = ref.read(draftEvidenceRepositoryProvider);
      final samples = sampleReadings.isEmpty
          ? [suggestedReading ?? reading]
          : sampleReadings;
      String? finalObservationId;
      for (var index = 0; index < samples.length; index++) {
        final obsId =
            '${state.surveyId}:$stationCode:${now.microsecondsSinceEpoch}:$index';
        finalObservationId = obsId;
        await repo.recordObservation(
          DraftReadingObservation(
            id: obsId,
            surveyId: state.surveyId,
            station: stationCode,
            capturedAt: now.subtract(
              Duration(seconds: (samples.length - index - 1) * 2),
            ),
            imagePath: index == samples.length - 1 ? imagePath : null,
            videoPath: index == samples.length - 1 ? videoPath : null,
            imageSha256: index == samples.length - 1 ? imageSha256 : null,
            rawOcrText: index == samples.length - 1 ? rawOcrText : null,
            suggestedReading: samples[index],
            confidence: confidence.toDouble(),
            modelVersion: 'mlkit-latin-v1',
            source: imagePath != null ? 'camera' : 'manual',
          ),
        );
      }
      await repo.recordReview(
        DraftReadingReview(
          id: 'rev:$finalObservationId',
          observationId: finalObservationId!,
          surveyId: state.surveyId,
          station: stationCode,
          action: isManualOverride
              ? DraftReadingReviewAction.corrected
              : DraftReadingReviewAction.accepted,
          reviewedAt: now,
          reviewedReading: reading,
          correctionReason: isManualOverride ? 'Surveyor verified edit' : null,
        ),
      );
    } catch (_) {}
  }

  Future<void> submitSurvey() async {
    if (!state.hasRequiredReadings) {
      throw StateError(
        'Capture all required draft stations before submitting.',
      );
    }
    state = state.copyWith(isSubmitting: true);
    final calc = state.calculation;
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
      'readings': {
        'FP': state.fp,
        'FS': state.fs,
        'MP': state.mp,
        'MS': state.ms,
        'AP': state.ap,
        'AS': state.asDraft,
      },
    };

    try {
      final db = ref.read(appDatabaseProvider);
      await db
          .into(db.surveyRecords)
          .insertOnConflictUpdate(
            SurveyRecordsCompanion.insert(
              id: state.surveyId,
              shipId: state.ship.id,
              status: 'submitted',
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
    } catch (_) {}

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

    state = state.copyWith(
      isSubmitting: false,
      isSyncedToServer: synced,
      syncStatusMessage: message,
    );
  }

  Future<void> _pushSurveyPayload(Map<String, dynamic> payload) async {
    final api = ref.read(apiClientProvider);
    String? vesselId = payload['vessel_id']?.toString();
    if (vesselId == null || vesselId.isEmpty) {
      final vesselsRes = await api.get<Map<String, dynamic>>(
        '/api/v1/vessels',
        queryParameters: {'search': payload['ship_name']},
      );
      final list = (vesselsRes.data?['data'] as List<dynamic>?) ?? [];
      final expectedName = payload['ship_name'].toString().trim().toLowerCase();
      final expectedImo = payload['imo'].toString().trim().toLowerCase();
      for (final item in list.whereType<Map<String, dynamic>>()) {
        final name = item['name'].toString().trim().toLowerCase();
        final imo = item['imo_number'].toString().trim().toLowerCase();
        if (name == expectedName ||
            (expectedImo.isNotEmpty && imo == expectedImo)) {
          vesselId = item['id']?.toString();
          break;
        }
      }
    }
    if (vesselId == null) {
      throw StateError('The selected ship is not configured on the server.');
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
        'payload': {'alongside_side': payload['alongside_side']},
        'bl_cargo_mt': payload['bl_cargo_mt'],
        'shore_scale_cargo_mt': payload['shore_scale_cargo_mt'],
        'remarks': payload['remarks'],
        'status': 'submitted',
      },
    );

    await api.post<dynamic>(
      '/api/v1/surveys/$surveyId/calculate',
      data: {'readings': payload['readings'], 'density': payload['density']},
    );

    await api.post<dynamic>('/api/v1/surveys/$surveyId/submit');
  }
}
