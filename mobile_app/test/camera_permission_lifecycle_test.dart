import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/features/draft_survey/presentation/pages/live_draft_camera_page.dart';

class _PendingPermissionCamera extends CameraPlatform {
  int requests = 0;
  final result = Completer<List<CameraDescription>>();

  @override
  Future<List<CameraDescription>> availableCameras() {
    requests++;
    return result.future;
  }
}

void main() {
  testWidgets('permission dialog resume does not request permission twice', (
    tester,
  ) async {
    final original = CameraPlatform.instance;
    final camera = _PendingPermissionCamera();
    CameraPlatform.instance = camera;
    addTearDown(() => CameraPlatform.instance = original);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LiveDraftCameraPage(
            stationCode: 'FP',
            stationName: 'Forward - Port',
          ),
        ),
      ),
    );
    expect(camera.requests, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(camera.requests, 1);
    camera.result.completeError(
      CameraException('CameraAccessDenied', 'Denied'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Camera unavailable.'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(camera.requests, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
