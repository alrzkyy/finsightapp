import 'package:finsight/core/database/sqlite_database_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final databaseProvider = Provider<SqliteDatabaseService>((ref) {
  final service = SqliteDatabaseService();
  service.init();
  return service;
});
