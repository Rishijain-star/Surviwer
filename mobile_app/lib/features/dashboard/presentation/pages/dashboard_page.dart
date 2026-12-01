import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_database/database_provider.dart';
import '../../../draft_survey/presentation/providers/active_survey_provider.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  List<_RecentSurvey> _recentSurveys = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecentSurveys();
  }

  Future<void> _loadRecentSurveys() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(activeSurveyProvider.notifier).syncPendingSurveys();
    } catch (_) {
    }
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.get<Map<String, dynamic>>(
        '/api/v1/surveys',
        queryParameters: {'per_page': 10},
      );
      final list = (res.data?['data'] as List<dynamic>?) ?? [];
      final mapped = list.whereType<Map<String, dynamic>>().map((s) {
        final vessel = s['vessel'] as Map<String, dynamic>?;
        return _RecentSurvey(
          vesselName: (vessel?['name'] ?? s['id'] ?? 'Survey').toString(),
          date: (s['survey_date'] ?? '—').toString(),
          status: (s['status'] ?? 'draft').toString(),
        );
      }).toList();

      if (mounted) {
        setState(() {
          _recentSurveys = mapped;
          _isLoading = false;
        });
      }
    } catch (_) {
      try {
        final db = ref.read(appDatabaseProvider);
        final rows = await db.select(db.surveyRecords).get();
        final mapped = rows.reversed.take(10).map((row) {
          String shipName = row.shipId;
          String date = 'Offline';
          try {
            final payload = jsonDecode(row.payloadJson) as Map<String, dynamic>;
            shipName = (payload['ship_name'] ?? row.shipId).toString();
            date = (payload['survey_date'] ?? 'Offline').toString();
          } catch (_) {}
          return _RecentSurvey(
            vesselName: shipName,
            date: date,
            status: row.status,
          );
        }).toList();
        if (mounted) {
          setState(() {
            _recentSurveys = mapped;
            _isLoading = false;
          });
        }
      } catch (_) {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _syncNow() async {
    final count =
        await ref.read(activeSurveyProvider.notifier).syncPendingSurveys();
    await _loadRecentSurveys();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count > 0
              ? 'Synced $count offline survey(s) to server.'
              : 'All surveys are up to date.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadRecentSurveys,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, size: 22),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isCompact = screenWidth < 360;
            final horizontalPadding = isCompact ? 14.0 : 18.0;
            final gridGap = isCompact ? 12.0 : 16.0;
            final actionAspectRatio = isCompact ? 1.12 : 1.20;
            const actionIconSize = 32.0;
            const actionFontSize = 15.0;

            return RefreshIndicator(
              onRefresh: _loadRecentSurveys,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  18,
                  horizontalPadding,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: gridGap,
                      crossAxisSpacing: gridGap,
                      childAspectRatio: actionAspectRatio,
                      children: [
                        _DashboardAction(
                          label: 'New Survey',
                          icon: Icons.assignment_add,
                          highlighted: true,
                          iconSize: actionIconSize,
                          fontSize: actionFontSize,
                          onTap: () => context.pushNamed(RouteNames.selectShip),
                        ),
                        _DashboardAction(
                          label: 'Surveys',
                          icon: Icons.fact_check_outlined,
                          iconSize: actionIconSize,
                          fontSize: actionFontSize,
                          onTap: _loadRecentSurveys,
                        ),
                        _DashboardAction(
                          label: 'Ships',
                          icon: Icons.directions_boat_outlined,
                          iconSize: actionIconSize,
                          fontSize: actionFontSize,
                          onTap: () => context.pushNamed(RouteNames.selectShip),
                        ),
                        _DashboardAction(
                          label: 'Sync',
                          icon: Icons.sync_rounded,
                          iconSize: actionIconSize,
                          fontSize: actionFontSize,
                          onTap: _syncNow,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Recent Surveys',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_recentSurveys.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Text(
                          'No surveys synced yet. Tap "New Survey" to start.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      ..._recentSurveys.map(
                        (survey) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _RecentSurveyCard(survey: survey),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RecentSurvey {
  const _RecentSurvey({
    required this.vesselName,
    required this.date,
    required this.status,
  });

  final String vesselName;
  final String date;
  final String status;
}

class _DashboardAction extends StatelessWidget {
  const _DashboardAction({
    required this.label,
    required this.icon,
    required this.iconSize,
    required this.fontSize,
    this.highlighted = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final double iconSize;
  final double fontSize;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? const Color(0xFFEDF6FF) : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlighted ? AppColors.oceanBlue : AppColors.border,
              width: highlighted ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: iconSize,
                color: highlighted ? AppColors.oceanBlue : AppColors.primaryNavy,
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentSurveyCard extends StatelessWidget {
  const _RecentSurveyCard({required this.survey});

  final _RecentSurvey survey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.directions_boat_filled,
              color: AppColors.primaryNavy,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  survey.vesselName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  survey.date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: survey.status == 'approved'
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              survey.status.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: survey.status == 'approved'
                    ? const Color(0xFF15803D)
                    : AppColors.oceanBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
