import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_database/app_database.dart'
    show ShipParticularsCompanion;
import '../../../../core/storage/local_database/database_provider.dart';
import '../../../draft_survey/domain/services/draft_survey_calculator.dart';
import '../../../draft_survey/presentation/providers/active_survey_provider.dart';
import '../../domain/entities/ship.dart';

class ShipParticularsPage extends StatelessWidget {
  const ShipParticularsPage({required this.ship, super.key});

  final Ship ship;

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
          'Ship Particulars',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, size: 24),
          tooltip: 'Back',
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _ParticularsCard(ship: ship),
                    const SizedBox(height: 28),
                    _ParticularsActions(ship: ship),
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

class _ParticularsActions extends ConsumerWidget {
  const _ParticularsActions({required this.ship});

  final Ship ship;

  Future<List<HydrostaticPoint>> _loadHydrostaticPoints(
    WidgetRef ref,
    Ship ship,
  ) async {
    if (ship.id.isEmpty) return const [];
    final db = ref.read(appDatabaseProvider);
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.get<Map<String, dynamic>>(
        '/api/v1/vessels/${ship.id}',
      );
      final rawPoints =
          (res.data?['hydrostatic_points'] as List<dynamic>?) ?? [];
      if (rawPoints.isNotEmpty) {
        await db
            .into(db.shipParticulars)
            .insertOnConflictUpdate(
              ShipParticularsCompanion.insert(
                id: 'vessel:${ship.id}',
                shipId: ship.id,
                payloadJson: jsonEncode(rawPoints),
                updatedAt: DateTime.now().toUtc(),
              ),
            );
      }
      return _parsePoints(rawPoints);
    } catch (_) {
      try {
        final row = await (db.select(
          db.shipParticulars,
        )..where((t) => t.shipId.equals(ship.id))).getSingleOrNull();
        if (row != null) {
          final decoded = jsonDecode(row.payloadJson) as List<dynamic>;
          return _parsePoints(decoded);
        }
      } catch (_) {}
      return const [];
    }
  }

  List<HydrostaticPoint> _parsePoints(List<dynamic> rawPoints) {
    double toDouble(dynamic v) =>
        v is num ? v.toDouble() : (double.tryParse(v.toString()) ?? 0.0);
    return rawPoints
        .whereType<Map<String, dynamic>>()
        .map(
          (p) => HydrostaticPoint(
            draft: toDouble(p['draft_m']),
            displacement: toDouble(p['displacement_mt']),
            lcf: toDouble(p['lcf_m']),
            tpc: toDouble(p['tpc_mt_per_cm']),
            mctc: toDouble(p['mtc_mt_m']),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _OutlineActionButton(
          icon: Icons.description_outlined,
          label: 'Stability Booklet',
          onPressed: () async {
            final points = await _loadHydrostaticPoints(ref, ship);
            if (!context.mounted) return;
            showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Stability Booklet'),
                content: Text(
                  points.isEmpty
                      ? 'No hydrostatic table is cached for this ship yet.'
                      : '${points.length} hydrostatic points are available for calculation.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        _OutlineActionButton(
          icon: Icons.content_paste_search_rounded,
          label: 'Survey History',
          onPressed: () => context.pushNamed(
            RouteNames.surveyHistory,
            extra: {'vesselId': ship.id, 'vesselName': ship.name},
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          width: double.infinity,
          child: FilledButton(
            onPressed: () async {
              final points = await _loadHydrostaticPoints(ref, ship);
              ref
                  .read(activeSurveyProvider.notifier)
                  .selectShip(ship, hydrostaticTable: points);
              if (context.mounted) {
                context.pushNamed(RouteNames.newSurvey);
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.referenceActionBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Proceed',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ParticularsCard extends StatelessWidget {
  const _ParticularsCard({required this.ship});

  final Ship ship;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B2D4F),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _ShipImage(ship: ship),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ship.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'IMO: ${ship.imo}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          _ParticularRow(
            icon: Icons.straighten_rounded,
            label: 'Length (LOA)',
            value: ship.length,
          ),
          _ParticularRow(
            icon: Icons.horizontal_rule_rounded,
            label: 'Breadth',
            value: ship.breadth,
          ),
          _ParticularRow(
            icon: Icons.height_rounded,
            label: 'Depth',
            value: ship.depth,
          ),
          _ParticularRow(
            icon: Icons.anchor_rounded,
            label: 'Deadweight',
            value: ship.deadweight,
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _ParticularRow extends StatelessWidget {
  const _ParticularRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.divider))
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryNavy, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShipImage extends StatelessWidget {
  const _ShipImage({required this.ship});

  final Ship ship;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 72,
        height: 72,
        child: ship.showPlaceholder
            ? const ColoredBox(color: Color(0xFFE8EEF5))
            : Image.asset(
                'assets/images/rinson-chory-2vPGGOU-wLA-unsplash.jpg',
                fit: BoxFit.cover,
                alignment: ship.alignment,
                filterQuality: FilterQuality.high,
              ),
      ),
    );
  }
}

class _OutlineActionButton extends StatelessWidget {
  const _OutlineActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.oceanBlue,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: Color(0xFFB7D4F0)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
