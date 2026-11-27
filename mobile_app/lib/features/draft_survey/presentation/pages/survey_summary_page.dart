import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';

class SurveySummaryPage extends StatelessWidget {
  const SurveySummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'Survey Summary',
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
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.qr_code_2_rounded, size: 24),
            tooltip: 'QR Code',
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: AppColors.background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120B2D4F),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [

                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 58,
                          height: 58,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/images/rinson-chory-2vPGGOU-wLA-unsplash.jpg',
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                              ),
                              Container(
                                color: Colors.black.withValues(alpha: 0.2),
                                alignment: Alignment.center,
                                child: const Text(
                                  'Bulk Carrier',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'MV Ocean Star',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'IMO: 9823456',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                  const SizedBox(height: 6),

                  _summaryRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Date',
                    value: '14 Nov 2026',
                  ),
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                  _summaryRow(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: 'Mumbai',
                  ),
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                  _summaryRow(
                    icon: Icons.straighten_rounded,
                    label: 'Mean Draft',
                    value: '9.49 m',
                  ),
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                  _summaryRow(
                    icon: Icons.scale_outlined,
                    label: 'Displacement',
                    value: '72,380 MT',
                  ),
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                  _summaryRow(
                    icon: Icons.receipt_long_outlined,
                    label: 'Cargo Uplift (B/L)',
                    value: '65,000 MT',
                  ),
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                  _summaryRow(
                    icon: Icons.inventory_2_outlined,
                    label: 'Cargo (Draft Survey)',
                    value: '65,280 MT',
                  ),
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                  _summaryRow(
                    icon: Icons.monitor_weight_outlined,
                    label: 'Shore Scale Figure',
                    value: '65,190 MT',
                  ),
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                  _discrepancyRow(
                    blMt: 65000,
                    draftMt: 65280,
                  ),
                  const SizedBox(height: 22),

                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.pushNamed(RouteNames.surveyReport);
                      },
                      icon: const Icon(
                        Icons.description_outlined,
                        size: 22,
                      ),
                      label: const Text(
                        'Preview Report',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.oceanBlue,
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(
                          color: Color(0xFF68AEE8),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        context.pushNamed(RouteNames.surveySuccess);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.referenceActionBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 2,
                      ),
                      child: const Text(
                        'Submit Survey',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.referenceIconBlue, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _discrepancyRow({
    required double blMt,
    required double draftMt,
  }) {
    final diffMt = draftMt - blMt;
    final pct = blMt > 0 ? (diffMt / blMt) * 100 : 0.0;
    final isOverLimit = pct.abs() > 0.5;
    final sign = diffMt >= 0 ? '+' : '';
    final formatted =
        '$sign${diffMt.toStringAsFixed(0)} MT ($sign${pct.toStringAsFixed(2)}%)';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(
            Icons.compare_arrows_rounded,
            color: isOverLimit ? const Color(0xFFDC2626) : AppColors.referenceIconBlue,
            size: 20,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Discrepancy (B/L vs Draft)',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isOverLimit ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              formatted,
              style: TextStyle(
                color: isOverLimit ? const Color(0xFFDC2626) : const Color(0xFF15803D),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

