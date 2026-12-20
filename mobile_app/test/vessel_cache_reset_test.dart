import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/core/storage/local_database/app_database.dart';
import 'package:surviwer/core/storage/local_database/database_provider.dart';
import 'package:surviwer/features/ships/presentation/pages/select_ship_page.dart';

class _VesselsApi implements ApiClient {
  _VesselsApi(this.offline);
  final bool offline;
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (offline) throw StateError('Offline');
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: {'data': [], 'last_page': 1} as T,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final offline in [false, true]) {
    testWidgets(
      offline
          ? 'genuine offline load retains cached vessel profiles'
          : 'authoritative empty server list removes deleted ship master cache',
      (tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final now = DateTime.now();
        await db
            .into(db.ships)
            .insert(
              ShipsCompanion.insert(
                id: 'old',
                name: 'Old cached vessel',
                updatedAt: now,
              ),
            );
        await db
            .into(db.shipParticulars)
            .insert(
              ShipParticularsCompanion.insert(
                id: 'vessel-profile:old',
                shipId: 'old',
                payloadJson:
                    '{"id":"old","name":"Old cached vessel","imo_number":"QA-OLD"}',
                updatedAt: now,
              ),
            );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              apiClientProvider.overrideWithValue(_VesselsApi(offline)),
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: const MaterialApp(home: SelectShipPage()),
          ),
        );
        await tester.pumpAndSettle();
        expect((await db.select(db.ships).get()).length, offline ? 1 : 0);
        expect(
          (await db.select(db.shipParticulars).get()).length,
          offline ? 1 : 0,
        );
        expect(
          find.text('Old cached vessel'),
          offline ? findsOneWidget : findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
