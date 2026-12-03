// The IndexedDB executor is intentionally retained for the web fallback until
// the app's browser database migration can move to the newer WASM executor.
// ignore_for_file: deprecated_member_use, experimental_member_use

import 'package:drift/drift.dart';
import 'package:drift/web.dart';

QueryExecutor openDatabaseConnection() {
  return WebDatabase.withStorage(DriftWebStorage.indexedDb('surviwer'));
}
