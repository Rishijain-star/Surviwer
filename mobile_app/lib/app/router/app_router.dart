import 'package:go_router/go_router.dart';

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
  initialLocation: '/',
  routes: <RouteBase>[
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
