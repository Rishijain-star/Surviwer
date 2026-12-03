import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class SurveyReportPage extends ConsumerWidget {
  const SurveyReportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final survey = ref.watch(activeSurveyProvider);
    final calc = survey.calculation;
    final numFmt = NumberFormat('#,##0');

    final blText = survey.blCargoMt != null
        ? '${numFmt.format(survey.blCargoMt!.round())} MT'
        : 'Not Entered';
    final draftCargoText =
        '${numFmt.format(survey.draftSurveyCargoMt.round())} MT';
    final shoreText = survey.shoreScaleCargoMt != null
        ? '${numFmt.format(survey.shoreScaleCargoMt!.round())} MT'
        : 'Not Entered';

    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'Survey Report',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Share PDF report',
            onPressed: () => _sharePdf(context, survey),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, size: 24),
          tooltip: 'Back',
        ),
      ),
      body: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: AppColors.background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF4FE),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.directions_boat_filled,
                          color: AppColors.primaryNavy,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vessel Draft Survey Report',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              survey.ship.name,
                              style: const TextStyle(
                                color: AppColors.oceanBlue,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'IMO: ${survey.ship.imo} • ${survey.formattedDate} • ${survey.port}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: 14),

                  const Text(
                    'DRAFT READINGS (M)',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2EAF2)),
                    ),
                    child: Column(
                      children: [
                        _tableDataRow(
                          leftCode: 'FP',
                          leftDraft: survey.fp.toStringAsFixed(2),
                          rightCode: 'FS',
                          rightDraft: survey.fs.toStringAsFixed(2),
                        ),
                        const Divider(height: 1, color: Color(0xFFE2EAF2)),
                        _tableDataRow(
                          leftCode: 'AP',
                          leftDraft: survey.ap.toStringAsFixed(2),
                          rightCode: 'AS',
                          rightDraft: survey.asDraft.toStringAsFixed(2),
                        ),
                        const Divider(height: 1, color: Color(0xFFE2EAF2)),
                        _tableDataRow(
                          leftCode: 'MP',
                          leftDraft: survey.mp.toStringAsFixed(2),
                          leftIsAuto: !survey.readings.containsKey('MP'),
                          rightCode: 'MS',
                          rightDraft: survey.ms.toStringAsFixed(2),
                          rightIsAuto: !survey.readings.containsKey('MS'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'HYDROSTATIC SUMMARY',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _hydroRow(
                    'Quarter Mean Draft',
                    '${calc.quarterMeanDraft.toStringAsFixed(2)} m',
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow(
                    'Final Displacement',
                    '${numFmt.format(calc.finalDisplacement.round())} MT',
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow(
                    'Trim (A/F)',
                    '${calc.realTrim.abs().toStringAsFixed(2)} m (${calc.realTrim >= 0 ? 'Aft' : 'Fwd'})',
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow('Hull Deflection', calc.hogSag),
                  const SizedBox(height: 20),

                  const Text(
                    'CARGO & FINANCIAL RECONCILIATION',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _hydroRow('Total Cargo Uplift (B/L)', blText),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow('Total Cargo (Draft Survey)', draftCargoText),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow('Cargo Figure (Shore Scale)', shoreText),
                  if (survey.discrepancyMt != null &&
                      survey.discrepancyPct != null) ...[
                    const Divider(height: 1, color: AppColors.divider),
                    _discrepancyReportRow(
                      diffMt: survey.discrepancyMt!,
                      pct: survey.discrepancyPct!,
                      isOverLimit: survey.isDiscrepancyOverLimit,
                    ),
                  ],
                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FAF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFB5EAD0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF08A65A),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Surveyor Authenticated • ${survey.surveyId}',
                            style: const TextStyle(
                              color: Color(0xFF1B4D36),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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

  Future<void> _sharePdf(BuildContext context, ActiveSurveyState survey) async {
    final calc = survey.calculation;
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'Vessel Draft Survey Report',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Vessel: ${survey.ship.name} | IMO: ${survey.ship.imo}'),
          pw.Text('Survey ID: ${survey.surveyId}'),
          pw.Text('Date: ${survey.formattedDate} | Port: ${survey.port}'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: const ['Station', 'Draft (m)'],
            data: [
              ['FP', survey.fp.toStringAsFixed(3)],
              ['FS', survey.fs.toStringAsFixed(3)],
              ['MP', survey.mp.toStringAsFixed(3)],
              ['MS', survey.ms.toStringAsFixed(3)],
              ['AP', survey.ap.toStringAsFixed(3)],
              ['AS', survey.asDraft.toStringAsFixed(3)],
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Quarter mean draft: ${calc.quarterMeanDraft.toStringAsFixed(3)} m',
          ),
          pw.Text(
            'Final displacement: ${calc.finalDisplacement.toStringAsFixed(3)} MT',
          ),
          pw.Text(
            'Draft survey cargo: ${survey.draftSurveyCargoMt.toStringAsFixed(3)} MT',
          ),
          pw.Text('Calculation version: federal-dart-v2'),
        ],
      ),
    );
    try {
      final bytes = await document.save();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              name: '${survey.surveyId}.pdf',
              mimeType: 'application/pdf',
            ),
          ],
          text: 'Draft survey report for ${survey.ship.name}',
        ),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share report: $error')),
        );
      }
    }
  }

  Widget _tableDataRow({
    required String leftCode,
    required String leftDraft,
    bool leftIsAuto = false,
    required String rightCode,
    required String rightDraft,
    bool rightIsAuto = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  leftCode,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (leftIsAuto) ...[const SizedBox(width: 6), _autoBadge()],
                const Spacer(),
                Text(
                  leftDraft,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(width: 1, height: 20, color: const Color(0xFFE2EAF2)),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Text(
                  rightCode,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (rightIsAuto) ...[const SizedBox(width: 6), _autoBadge()],
                const Spacer(),
                Text(
                  rightDraft,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _autoBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFFFF7),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFB5EAD0)),
      ),
      child: const Text(
        'Auto',
        style: TextStyle(
          color: Color(0xFF08A65A),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _hydroRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _discrepancyReportRow({
    required double diffMt,
    required double pct,
    required bool isOverLimit,
  }) {
    final sign = diffMt >= 0 ? '+' : '';
    final formatted =
        '$sign${diffMt.toStringAsFixed(0)} MT ($sign${pct.toStringAsFixed(2)}%)';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Discrepancy (B/L vs Draft)',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isOverLimit
                  ? const Color(0xFFFEE2E2)
                  : const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isOverLimit
                    ? const Color(0xFFFECACA)
                    : const Color(0xFFBBF7D0),
              ),
            ),
            child: Text(
              formatted,
              style: TextStyle(
                color: isOverLimit
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF15803D),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
