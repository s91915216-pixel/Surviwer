import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/errors/app_exception.dart';
import '../core/network/api_client.dart';
import 'config/app_config.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

class VesselDraftSurveyApp extends ConsumerStatefulWidget {
  const VesselDraftSurveyApp({super.key});
  @override
  ConsumerState<VesselDraftSurveyApp> createState() =>
      _VesselDraftSurveyAppState();
}

class _VesselDraftSurveyAppState extends ConsumerState<VesselDraftSurveyApp>
    with WidgetsBindingObserver {
  StreamSubscription<List<ConnectivityResult>>? _connection;
  bool _validating = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connection = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((result) => result != ConnectivityResult.none))
        _revalidate();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connection?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _revalidate();
  }

  Future<void> _revalidate() async {
    if (_validating) return;
    _validating = true;
    final api = ref.read(apiClientProvider);
    try {
      if (await api.readAccessToken() == null) return;
      final cached = await api.readCachedUser();
      final response = await api.get<Map<String, dynamic>>('/api/v1/auth/me');
      final user = response.data?['user'] as Map<String, dynamic>?;
      if (user == null ||
          user['is_active'] != true ||
          cached?['role'] != user['role']) {
        await api.clearAccessToken();
        await api.clearCachedUser();
        appRouter.go('/');
        return;
      }
      await api.saveCachedUser(user);
    } catch (error) {
      if ((error is ApiException &&
              (error.statusCode == 401 || error.statusCode == 403)) ||
          !AppConfig.allowOfflineAccess ||
          !await api.hasValidOfflineSession())
        appRouter.go('/');
    } finally {
      _validating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Vessel Draft Survey',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
