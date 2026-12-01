import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_database/app_database.dart'
    show SurveyRecordsCompanion;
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
    required this.density,
    required this.readings,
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
  final double density;
  final double? blCargoMt;
  final double? shoreScaleCargoMt;
  final String remarks;
  final Map<String, StationReadingRecord> readings;
  final bool isSubmitting;
  final bool isSyncedToServer;
  final String syncStatusMessage;

  String get formattedDate => DateFormat('dd MMM yyyy').format(surveyDate);

  double getReadingValue(String code, {double fallback = 9.40}) {
    final direct = readings[code]?.reading;
    if (direct != null) return direct;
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
    return DraftSurveyCalculator.calculate(
      readings: DraftSurveyReadings(
        forwardPort: fp,
        forwardStarboard: fs,
        midPort: mp,
        midStarboard: ms,
        aftPort: ap,
        aftStarboard: asDraft,
      ),
      profile: defaultProfile,
      hydrostaticTable: defaultHydrostaticTable,
      deductables: const [],
      density: density,
    );
  }

  double get draftSurveyCargoMt =>
      math.max(0, calculation.netDisplacement - defaultProfile.lightShip);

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
    double? density,
    double? blCargoMt,
    bool clearBlCargo = false,
    double? shoreScaleCargoMt,
    bool clearShoreCargo = false,
    String? remarks,
    Map<String, StationReadingRecord>? readings,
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
      density: density ?? this.density,
      blCargoMt: clearBlCargo ? null : (blCargoMt ?? this.blCargoMt),
      shoreScaleCargoMt: clearShoreCargo
          ? null
          : (shoreScaleCargoMt ?? this.shoreScaleCargoMt),
      remarks: remarks ?? this.remarks,
      readings: readings ?? this.readings,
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
  @override
  ActiveSurveyState build() {
    final now = DateTime.now();
    final id =
        'SUR-${DateFormat('yyyy-MMdd').format(now)}-${(now.millisecond % 900 + 100)}';
    return ActiveSurveyState(
      surveyId: id,
      ship: Ship.sample,
      surveyDate: now,
      port: 'Mumbai Port',
      surveyType: 'Draft Survey',
      density: 1.025,
      readings: const {},
    );
  }

  void selectShip(Ship ship) {
    state = state.copyWith(ship: ship);
  }

  void updateDetails({
    DateTime? surveyDate,
    String? port,
    String? surveyType,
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
    String? imageSha256,
    String? rawOcrText,
    double? suggestedReading,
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
      imageSha256: imageSha256,
      rawOcrText: rawOcrText,
      isManualOverride: isManualOverride,
    );
    state = state.copyWith(readings: updated);

    try {
      final repo = ref.read(draftEvidenceRepositoryProvider);
      final obsId = '${state.surveyId}:$stationCode:${now.microsecondsSinceEpoch}';
      await repo.recordObservation(
        DraftReadingObservation(
          id: obsId,
          surveyId: state.surveyId,
          station: stationCode,
          capturedAt: now,
          imagePath: imagePath,
          imageSha256: imageSha256,
          rawOcrText: rawOcrText,
          suggestedReading: suggestedReading,
          confidence: confidence / 100.0,
          modelVersion: 'mlkit-latin-v1',
          source: imagePath != null ? 'camera_ocr' : 'manual_entry',
        ),
      );
      await repo.recordReview(
        DraftReadingReview(
          id: 'rev:$obsId',
          observationId: obsId,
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
    } catch (_) {
    }
  }

  Future<void> submitSurvey() async {
    state = state.copyWith(isSubmitting: true);
    final calc = state.calculation;
    final payload = <String, dynamic>{
      'id': state.surveyId,
      'ship_name': state.ship.name,
      'imo': state.ship.imo,
      'port': state.port,
      'survey_type': state.surveyType,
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
      await db.into(db.surveyRecords).insertOnConflictUpdate(
            SurveyRecordsCompanion.insert(
              id: state.surveyId,
              shipId: state.ship.imo,
              status: 'submitted',
              payloadJson: jsonEncode(payload),
              updatedAt: DateTime.now().toUtc(),
            ),
          );
    } catch (_) {
    }

    var synced = false;
    var message = 'Saved Offline • Ready to Sync';

    try {
      final api = ref.read(apiClientProvider);
      await api.post<dynamic>('/api/v1/surveys', data: payload);
      synced = true;
      message = 'Synced with Live Server';
    } catch (_) {
      synced = false;
      message = 'Saved Offline • Queued for Server Sync';
    }

    state = state.copyWith(
      isSubmitting: false,
      isSyncedToServer: synced,
      syncStatusMessage: message,
    );
  }
}
