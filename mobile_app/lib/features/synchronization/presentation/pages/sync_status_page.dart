import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/local_database/app_database.dart';
import '../../../../core/storage/local_database/database_provider.dart';
import '../../../draft_survey/presentation/providers/active_survey_provider.dart';

class SyncStatusPage extends ConsumerStatefulWidget {
  const SyncStatusPage({super.key});
  @override
  ConsumerState<SyncStatusPage> createState() => _SyncStatusPageState();
}

class _SyncStatusPageState extends ConsumerState<SyncStatusPage> {
  bool _retrying = false;
  @override
  Widget build(BuildContext context) {
    final db = ref.watch(appDatabaseProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pending synchronization')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Records remain on this device until the server acknowledges them. Missing evidence must be restored before retrying.',
            ),
          ),
          AsyncFilledButton(
            onPressed: _retrying
                ? null
                : () async {
                    setState(() => _retrying = true);
                    try {
                      await db
                          .update(db.syncQueueEntries)
                          .write(
                            SyncQueueEntriesCompanion(
                              availableAt: Value(DateTime.now().toUtc()),
                            ),
                          );
                      await ref
                          .read(activeSurveyProvider.notifier)
                          .syncPendingSurveys();
                    } catch (error) {
                      if (context.mounted)
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Retry failed: $error')),
                        );
                    } finally {
                      if (mounted) setState(() => _retrying = false);
                    }
                  },
            child: Text(_retrying ? 'Retrying…' : 'Retry pending records'),
          ),
          Expanded(
            child: StreamBuilder<List<SyncQueueEntry>>(
              stream: db.select(db.syncQueueEntries).watch(),
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return const Center(
                    child: Text(
                      'Could not read the local sync queue. Reopen this page to retry.',
                    ),
                  );
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                if (snapshot.data!.isEmpty)
                  return const Center(child: Text('No pending records.'));
                return ListView(
                  children: snapshot.data!
                      .map(
                        (entry) => ListTile(
                          title: Text('${entry.entityType}: ${entry.entityId}'),
                          subtitle: Text(
                            'Attempts: ${entry.attemptCount}\nNext retry: ${entry.availableAt.toLocal()}\n${entry.lastError ?? 'Waiting for synchronization'}',
                          ),
                          isThreeLine: true,
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
