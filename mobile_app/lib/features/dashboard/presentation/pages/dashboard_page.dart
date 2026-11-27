import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/router/route_names.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _recentSurveys = <_RecentSurvey>[
    _RecentSurvey(
      vesselName: 'MV Ocean Star',
      date: '14 Nov 2026',
      imageAlignment: Alignment.topCenter,
    ),
    _RecentSurvey(
      vesselName: 'MV Blue Ridge',
      date: '10 Nov 2026',
      imageAlignment: Alignment.bottomCenter,
    ),
  ];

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
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(Icons.menu_rounded, size: 24),
          tooltip: 'Open menu',
        ),
        actions: [
          IconButton(
            onPressed: () {},
            tooltip: 'Notifications',
            icon: const _NotificationIcon(),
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

            return SingleChildScrollView(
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
                        icon: _ActionIcon.newSurvey,
                        highlighted: true,
                        iconSize: actionIconSize,
                        fontSize: actionFontSize,
                        onTap: () => context.pushNamed(RouteNames.selectShip),
                      ),
                      _DashboardAction(
                        label: 'Surveys',
                        icon: _ActionIcon.surveys,
                        iconSize: actionIconSize,
                        fontSize: actionFontSize,
                      ),
                      _DashboardAction(
                        label: 'Ships',
                        icon: _ActionIcon.ships,
                        iconSize: actionIconSize,
                        fontSize: actionFontSize,
                        onTap: () => context.pushNamed(RouteNames.selectShip),
                      ),
                      _DashboardAction(
                        label: 'Sync',
                        icon: _ActionIcon.sync,
                        iconSize: actionIconSize,
                        fontSize: actionFontSize,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Recent Surveys',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.oceanBlue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'View All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._recentSurveys.map(
                    (survey) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _RecentSurveyCard(
                        survey: survey,
                        compact: isCompact,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardAction extends StatelessWidget {
  const _DashboardAction({
    required this.label,
    required this.icon,
    this.highlighted = false,
    required this.iconSize,
    required this.fontSize,
    this.onTap,
  });

  final String label;
  final _ActionIcon icon;
  final bool highlighted;
  final double iconSize;
  final double fontSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? const Color(0xFFFFFBF0) : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlighted ? const Color(0xFFF3D26A) : AppColors.border,
              width: highlighted ? 1.5 : 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D0B2D4F),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _iconData(icon),
                color: AppColors.primaryNavy,
                size: iconSize,
              ),
              const SizedBox(height: 10),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconData(_ActionIcon value) {
    return switch (value) {
      _ActionIcon.newSurvey => Icons.add_rounded,
      _ActionIcon.surveys => Icons.receipt_long_outlined,
      _ActionIcon.ships => Icons.directions_boat_filled,
      _ActionIcon.sync => Icons.cloud_upload_outlined,
    };
  }
}

class _RecentSurveyCard extends StatelessWidget {
  const _RecentSurveyCard({required this.survey, required this.compact});

  final _RecentSurvey survey;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D0B2D4F),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Image.asset(
                    'assets/images/rinson-chory-2vPGGOU-wLA-unsplash.jpg',
                    fit: BoxFit.cover,
                    alignment: survey.imageAlignment,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      survey.vesselName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      survey.date,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.oceanBlue,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.notifications_none_rounded, size: 24),
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: Color(0xFFFFC107),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentSurvey {
  const _RecentSurvey({
    required this.vesselName,
    required this.date,
    required this.imageAlignment,
  });

  final String vesselName;
  final String date;
  final Alignment imageAlignment;
}

enum _ActionIcon { newSurvey, surveys, ships, sync }
