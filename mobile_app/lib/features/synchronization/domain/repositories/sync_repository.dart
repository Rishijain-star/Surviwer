import '../entities/sync_item.dart';

abstract interface class SyncRepository {
  Future<void> enqueue(SyncItem item);
  Future<List<SyncItem>> pendingItems();
}
