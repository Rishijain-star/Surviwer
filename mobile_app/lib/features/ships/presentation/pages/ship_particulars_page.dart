import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _OutlineActionButton(
          icon: Icons.description_outlined,
          label: 'Stability Booklet',
          onPressed: () {},
        ),
        const SizedBox(height: 10),
        _OutlineActionButton(
          icon: Icons.content_paste_search_rounded,
          label: 'Survey History',
          onPressed: () {},
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              ref.read(activeSurveyProvider.notifier).selectShip(ship);
              context.pushNamed(RouteNames.newSurvey);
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
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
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
