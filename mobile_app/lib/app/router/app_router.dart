import 'package:go_router/go_router.dart';
import '../../features/dashboard/presentation/pages/privacy_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../features/synchronization/presentation/pages/sync_status_page.dart';
import '../../core/errors/app_exception.dart';
import '../config/app_config.dart';

import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/admin_fleet_page.dart';
import '../../features/admin/presentation/pages/admin_stability_page.dart';
import '../../features/admin/presentation/pages/admin_surveyors_page.dart';
import '../../features/admin/presentation/pages/admin_surveys_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dashboard/presentation/pages/home_page.dart';
import '../../features/dashboard/presentation/pages/profile_page.dart';
import '../../features/dashboard/presentation/pages/survey_details_page.dart';
import '../../features/dashboard/presentation/pages/survey_history_page.dart';
import '../../features/ships/domain/entities/ship.dart';
import '../../features/ships/presentation/pages/select_ship_page.dart';
import '../../features/ships/presentation/pages/ship_particulars_page.dart';
import '../../features/draft_survey/presentation/pages/calculated_drafts_page.dart';
import '../../features/draft_survey/presentation/providers/active_survey_provider.dart';
import '../../features/draft_survey/presentation/pages/calculation_result_page.dart';
import '../../features/draft_survey/presentation/pages/capture_drafts_page.dart';
import '../../features/draft_survey/presentation/pages/live_draft_camera_page.dart';
import '../../features/draft_survey/presentation/pages/detected_reading_page.dart';
import '../../features/draft_survey/presentation/pages/draft_readings_summary_page.dart';
import '../../features/draft_survey/presentation/pages/new_survey_page.dart';
import '../../features/draft_survey/presentation/pages/survey_report_page.dart';
import '../../features/draft_survey/presentation/pages/survey_success_page.dart';
import '../../features/draft_survey/presentation/pages/survey_summary_page.dart';
import 'route_names.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/startup',
  refreshListenable: sessionRevision,
  redirect: (context, state) async {
    if (state.uri.path == '/' ||
        state.uri.path == '/privacy' ||
        state.uri.path == '/startup')
      return null;
    final container = ProviderScope.containerOf(context);
    final api = container.read(apiClientProvider);
    final token = await api.readAccessToken();
    if (token == null || token.isEmpty) return '/';
    try {
      final previousUser = await api.readCachedUser();
      final response = await api.get<Map<String, dynamic>>('/api/v1/auth/me');
      final user = response.data?['user'] as Map<String, dynamic>?;
      if (user == null ||
          user['is_active'] != true ||
          (previousUser != null && previousUser['role'] != user['role'])) {
        await api.clearAccessToken();
        await api.clearCachedUser();
        return '/';
      }
      await api.saveCachedUser(user);
      if (state.uri.path.startsWith('/admin') && user['role'] != 'admin')
        return '/dashboard';
    } catch (error) {
      if (error is ApiException &&
          (error.statusCode == 401 || error.statusCode == 403))
        return '/';
      if (state.uri.path.startsWith('/admin') ||
          !AppConfig.allowOfflineAccess ||
          !await api.hasValidOfflineSession())
        return '/';
    }
    final calculationRoutes = {
      '/calculated-drafts',
      '/calculation-result',
      '/survey-summary',
      '/survey-report',
    };
    if (calculationRoutes.contains(state.uri.path)) {
      final survey = container.read(activeSurveyProvider);
      if (survey.validationError != null) return '/draft-readings-summary';
    }
    return null;
  },
  routes: <RouteBase>[
    GoRoute(
      path: '/startup',
      builder: (context, state) => const HomePage(restoreSession: true),
    ),
    GoRoute(path: '/privacy', builder: (context, state) => const PrivacyPage()),
    GoRoute(
      path: '/sync-status',
      builder: (context, state) => const SyncStatusPage(),
    ),
    GoRoute(
      name: RouteNames.home,
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      name: RouteNames.dashboard,
      path: '/dashboard',
      builder: (context, state) => const DashboardPage(),
    ),
    GoRoute(
      name: RouteNames.profile,
      path: '/profile',
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      name: RouteNames.surveyDetails,
      path: '/survey-details',
      builder: (context, state) => SurveyDetailsPage(
        survey: state.extra is Map<String, dynamic>
            ? state.extra! as Map<String, dynamic>
            : const {},
      ),
    ),
    GoRoute(
      name: RouteNames.surveyHistory,
      path: '/survey-history',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? const {};
        return SurveyHistoryPage(
          vesselId: extra['vesselId'] as String? ?? '',
          vesselName: extra['vesselName'] as String? ?? 'Ship',
        );
      },
    ),
    GoRoute(
      name: RouteNames.selectShip,
      path: '/select-ship',
      builder: (context, state) => SelectShipPage(
        selectionOnly:
            (state.extra as Map<String, dynamic>?)?['selectionOnly'] == true,
      ),
    ),
    GoRoute(
      name: RouteNames.shipParticulars,
      path: '/ship-particulars',
      builder: (context, state) {
        final ship = state.extra is Ship ? state.extra! as Ship : Ship.sample;
        return ShipParticularsPage(ship: ship);
      },
    ),
    GoRoute(
      name: RouteNames.newSurvey,
      path: '/new-survey',
      builder: (context, state) => const NewSurveyPage(),
    ),
    GoRoute(
      name: RouteNames.captureDrafts,
      path: '/capture-drafts',
      builder: (context, state) => const CaptureDraftsPage(),
    ),
    GoRoute(
      name: RouteNames.liveDraftCamera,
      path: '/live-draft-camera',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? const {};
        return LiveDraftCameraPage(
          stationCode: extra['stationCode'] as String? ?? 'FP',
          stationName: extra['stationName'] as String? ?? 'Forward - Port (FP)',
        );
      },
    ),
    GoRoute(
      name: RouteNames.detectedReading,
      path: '/detected-reading',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return DetectedReadingPage(
          stationCode: extra?['stationCode'] as String? ?? 'FP',
          stationName: extra?['station'] as String? ?? 'Forward - Port (FP)',
          initialReading: extra?['reading'] as String? ?? '',
          confidence: extra?['confidence'] as int? ?? 0,
          imagePath: extra?['imagePath'] as String?,
          videoPath: extra?['videoPath'] as String?,
          imageSha256: extra?['imageSha256'] as String?,
          rawOcrText: extra?['rawOcrText'] as String?,
          extractionMetadata:
              extra?['extractionMetadata'] as Map<String, dynamic>? ?? const {},
          sampleReadings:
              (extra?['sampleReadings'] as List<dynamic>?)
                  ?.whereType<num>()
                  .map((value) => value.toDouble())
                  .toList() ??
              const [],
        );
      },
    ),
    GoRoute(
      name: RouteNames.draftReadingsSummary,
      path: '/draft-readings-summary',
      builder: (context, state) => const DraftReadingsSummaryPage(),
    ),
    GoRoute(
      name: RouteNames.calculatedDrafts,
      path: '/calculated-drafts',
      builder: (context, state) => const CalculatedDraftsPage(),
    ),
    GoRoute(
      name: RouteNames.calculationResult,
      path: '/calculation-result',
      builder: (context, state) => const CalculationResultPage(),
    ),
    GoRoute(
      name: RouteNames.surveySummary,
      path: '/survey-summary',
      builder: (context, state) => const SurveySummaryPage(),
    ),
    GoRoute(
      name: RouteNames.surveySuccess,
      path: '/survey-success',
      builder: (context, state) => const SurveySuccessPage(),
    ),
    GoRoute(
      name: RouteNames.surveyReport,
      path: '/survey-report',
      builder: (context, state) => const SurveyReportPage(),
    ),
    GoRoute(
      name: RouteNames.adminDashboard,
      path: '/admin',
      builder: (context, state) => const AdminDashboardPage(),
    ),
    GoRoute(
      name: RouteNames.adminFleet,
      path: '/admin/fleet',
      builder: (context, state) => const AdminFleetPage(),
    ),
    GoRoute(
      name: RouteNames.adminStability,
      path: '/admin/stability',
      builder: (context, state) => const AdminStabilityPage(),
    ),
    GoRoute(
      name: RouteNames.adminSurveyors,
      path: '/admin/surveyors',
      builder: (context, state) => const AdminSurveyorsPage(),
    ),
    GoRoute(
      name: RouteNames.adminSurveys,
      path: '/admin/surveys',
      builder: (context, state) => const AdminSurveysPage(),
    ),
  ],
);
