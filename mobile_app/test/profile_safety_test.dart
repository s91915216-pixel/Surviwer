import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/features/dashboard/presentation/pages/profile_page.dart';

class _Picker extends Mock implements ImagePicker {}

class _ProfileApi implements ApiClient {
  int writes = 0;
  Completer<Response<Map<String, dynamic>>>? load;
  Completer<void>? cache;
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (load != null) return await load!.future as Response<T>;
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data:
          {
                'user': {
                  'id': 1,
                  'name': 'QA user',
                  'email': 'qa@example.test',
                },
              }
              as T,
    );
  }

  @override
  Future<Response<T>> put<T>(String path, {Object? data}) async {
    writes++;
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data:
          {
                'user': {
                  'id': 1,
                  'name': 'Saved QA user',
                  'email': 'qa@example.test',
                },
              }
              as T,
    );
  }

  @override
  Future<void> saveCachedUser(Map<String, dynamic> user) async {
    if (cache != null) await cache!.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> open(
    WidgetTester tester,
    _ProfileApi api,
    _Picker picker,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(api),
          profileImagePickerProvider.overrideWithValue(picker),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pump();
  }

  Finder field(String label) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );
  Future<void> save(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Save Profile'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Profile'));
    await tester.pump();
  }

  testWidgets(
    'photo picker is serialized and native failures are recoverable',
    (tester) async {
      final api = _ProfileApi();
      final picker = _Picker();
      final picked = Completer<XFile?>();
      when(
        () => picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 88,
          maxWidth: 1600,
        ),
      ).thenAnswer((_) => picked.future);
      await open(tester, api, picker);
      await tester.tap(find.byKey(const Key('profile-photo-picker')));
      await tester.tap(find.byKey(const Key('profile-photo-picker')));
      verify(
        () => picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 88,
          maxWidth: 1600,
        ),
      ).called(1);
      picked.completeError(PlatformException(code: 'already_active'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('photo picker is already open'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      when(
        () => picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 88,
          maxWidth: 1600,
        ),
      ).thenAnswer((_) async => null);
      await tester.tap(find.byKey(const Key('profile-photo-picker')));
      await tester.pumpAndSettle();
      verify(
        () => picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 88,
          maxWidth: 1600,
        ),
      ).called(1);
    },
  );
  testWidgets('closing profile during picker completion is safe', (
    tester,
  ) async {
    final picker = _Picker();
    final picked = Completer<XFile?>();
    when(
      () => picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 1600,
      ),
    ).thenAnswer((_) => picked.future);
    await open(tester, _ProfileApi(), picker);
    await tester.tap(find.byKey(const Key('profile-photo-picker')));
    await tester.pumpWidget(const SizedBox.shrink());
    picked.complete(XFile('not-read-after-dispose.png'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'late profile response does not access disposed text controllers',
    (tester) async {
      final api = _ProfileApi()..load = Completer();
      await open(tester, api, _Picker());
      await tester.pumpWidget(const SizedBox.shrink());
      api.load!.complete(
        Response(
          requestOptions: RequestOptions(path: '/auth/me'),
          data: {
            'user': {'name': 'Late'},
          },
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
  for (final invalidEmail in [true, false]) {
    testWidgets(
      'profile rejects ${invalidEmail ? 'invalid email' : 'weak password'} before network writes',
      (tester) async {
        final api = _ProfileApi();
        await open(tester, api, _Picker());
        if (invalidEmail) {
          await tester.enterText(field('Email'), 'invalid');
        } else {
          await tester.scrollUntilVisible(
            field('New password (8+ characters)'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.enterText(
            field('New password (8+ characters)'),
            'short',
          );
        }
        await save(tester);
        expect(
          find.text(
            invalidEmail
                ? 'Enter a valid email address.'
                : 'New password must contain at least 8 characters.',
          ),
          findsOneWidget,
        );
        expect(api.writes, 0);
      },
    );
  }
  testWidgets('leaving while saved profile is cached is safe', (tester) async {
    final api = _ProfileApi()..cache = Completer();
    await open(tester, api, _Picker());
    await save(tester);
    expect(api.writes, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    api.cache!.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
