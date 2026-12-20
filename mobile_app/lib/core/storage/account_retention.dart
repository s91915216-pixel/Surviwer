import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'local_database/app_database.dart';

/// Called after acknowledged account deletion, or an explicitly confirmed logout.
/// Survey records on the server remain subject to the server retention policy.
Future<void> clearAccountData(AppDatabase db) async {
  await db.transaction(() async {
    for (final table in db.allTables.toList().reversed) {
      await db.delete(table).go();
    }
  });
  final root = await getApplicationSupportDirectory();
  final evidence = Directory(path.join(root.path, 'survey_evidence'));
  if (await evidence.exists()) await evidence.delete(recursive: true);
}
