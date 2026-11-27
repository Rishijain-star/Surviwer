enum SyncOperation { create, update, delete }

enum SyncStatus { pending, processing, succeeded, failed }

class SyncItem {
  const SyncItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payloadJson,
    required this.status,
    required this.attemptCount,
    required this.availableAt,
  });

  final String id;
  final String entityType;
  final String entityId;
  final SyncOperation operation;
  final String payloadJson;
  final SyncStatus status;
  final int attemptCount;
  final DateTime availableAt;
}
