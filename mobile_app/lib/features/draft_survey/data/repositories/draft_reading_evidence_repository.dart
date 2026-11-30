import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/storage/local_database/app_database.dart';
import '../../../synchronization/domain/entities/sync_item.dart';
import '../../domain/entities/draft_reading_evidence.dart' as evidence;

/// Persists raw reading evidence and append-only review events.
///
/// The repository deliberately never updates an observation or review event.
/// The latest accepted/corrected value is materialized in DraftReadings while
/// the source evidence remains available for accuracy metrics and audits.
class DraftReadingEvidenceRepository {
  DraftReadingEvidenceRepository(this._database);

  final AppDatabase _database;

  Future<void> recordObservation(
    evidence.DraftReadingObservation observation,
  ) async {
    await _database.transaction(() async {
      await _database
          .into(_database.draftReadingObservations)
          .insert(
            DraftReadingObservationsCompanion.insert(
              id: observation.id,
              surveyId: observation.surveyId,
              station: observation.station,
              capturedAt: observation.capturedAt.toUtc(),
              imagePath: Value(observation.imagePath),
              imageSha256: Value(observation.imageSha256),
              rawOcrText: Value(observation.rawOcrText),
              suggestedReading: Value(observation.suggestedReading),
              confidence: Value(observation.confidence),
              modelVersion: Value(observation.modelVersion),
              source: observation.source,
              createdAt: observation.createdAt.toUtc(),
            ),
          );
      await _enqueue(
        id: 'observation:${observation.id}',
        entityType: 'draft_reading_observation',
        entityId: observation.id,
        payload: _observationPayload(observation),
      );
    });
  }

  Future<void> recordReview(evidence.DraftReadingReview review) async {
    await _database.transaction(() async {
      final observation = await (_database.select(
        _database.draftReadingObservations,
      )..where((row) => row.id.equals(review.observationId))).getSingleOrNull();
      if (observation == null) {
        throw StateError(
          'Cannot review unknown reading observation ${review.observationId}.',
        );
      }
      if (observation.surveyId != review.surveyId ||
          observation.station != review.station) {
        throw StateError(
          'Review scope does not match the source reading observation.',
        );
      }

      await _database
          .into(_database.draftReadingReviewEvents)
          .insert(
            DraftReadingReviewEventsCompanion.insert(
              id: review.id,
              observationId: review.observationId,
              surveyId: review.surveyId,
              station: review.station,
              action: review.action.name,
              reviewedReading: Value(review.reviewedReading),
              correctionReason: Value(review.correctionReason),
              reviewerId: Value(review.reviewerId),
              reviewerRole: Value(review.reviewerRole),
              reviewedAt: review.reviewedAt.toUtc(),
              createdAt: review.createdAt.toUtc(),
            ),
          );

      if (review.action != evidence.DraftReadingReviewAction.rejected &&
          review.reviewedReading != null) {
        final materializedId = '${review.surveyId}:${review.station}';
        await _database
            .into(_database.draftReadings)
            .insertOnConflictUpdate(
              DraftReadingsCompanion.insert(
                id: materializedId,
                surveyId: review.surveyId,
                position: review.station,
                reading: review.reviewedReading!,
                capturedAt: review.reviewedAt.toUtc(),
                observationId: Value(review.observationId),
                reviewEventId: Value(review.id),
                confidence: Value(observation.confidence),
                isManualOverride: Value(
                  review.action == evidence.DraftReadingReviewAction.corrected,
                ),
              ),
            );
      }

      await _enqueue(
        id: 'review:${review.id}',
        entityType: 'draft_reading_review',
        entityId: review.id,
        payload: _reviewPayload(review),
      );
    });
  }

  Future<List<evidence.DraftReadingObservation>> observationsForSurvey(
    String surveyId,
  ) async {
    final rows = await (_database.select(
      _database.draftReadingObservations,
    )..where((row) => row.surveyId.equals(surveyId))).get();
    return rows
        .map(
          (row) => evidence.DraftReadingObservation(
            id: row.id,
            surveyId: row.surveyId,
            station: row.station,
            capturedAt: row.capturedAt,
            imagePath: row.imagePath,
            imageSha256: row.imageSha256,
            rawOcrText: row.rawOcrText,
            suggestedReading: row.suggestedReading,
            confidence: row.confidence,
            modelVersion: row.modelVersion,
            source: row.source,
            createdAt: row.createdAt,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _enqueue({
    required String id,
    required String entityType,
    required String entityId,
    required Map<String, Object?> payload,
  }) async {
    final now = DateTime.now().toUtc();
    await _database
        .into(_database.syncQueueEntries)
        .insertOnConflictUpdate(
          SyncQueueEntriesCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            operation: SyncOperation.create.name,
            payloadJson: jsonEncode(payload),
            status: SyncStatus.pending.name,
            availableAt: now,
            createdAt: now,
          ),
        );
  }

  Map<String, Object?> _observationPayload(
    evidence.DraftReadingObservation observation,
  ) => {
    'id': observation.id,
    'surveyId': observation.surveyId,
    'station': observation.station,
    'capturedAt': observation.capturedAt.toUtc().toIso8601String(),
    'imagePath': observation.imagePath,
    'imageSha256': observation.imageSha256,
    'rawOcrText': observation.rawOcrText,
    'suggestedReading': observation.suggestedReading,
    'confidence': observation.confidence,
    'modelVersion': observation.modelVersion,
    'source': observation.source,
    'createdAt': observation.createdAt.toUtc().toIso8601String(),
  };

  Map<String, Object?> _reviewPayload(evidence.DraftReadingReview review) => {
    'id': review.id,
    'observationId': review.observationId,
    'surveyId': review.surveyId,
    'station': review.station,
    'action': review.action.name,
    'reviewedReading': review.reviewedReading,
    'correctionReason': review.correctionReason,
    'reviewerId': review.reviewerId,
    'reviewerRole': review.reviewerRole,
    'reviewedAt': review.reviewedAt.toUtc().toIso8601String(),
    'createdAt': review.createdAt.toUtc().toIso8601String(),
  };
}
