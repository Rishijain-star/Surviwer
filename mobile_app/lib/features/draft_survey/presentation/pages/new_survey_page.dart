import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';

class NewSurveyPage extends StatelessWidget {
  const NewSurveyPage({super.key});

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
          'New Survey',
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
            final isCompact = constraints.maxWidth < 360;
            final horizontalPadding = isCompact ? 16.0 : 20.0;

            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  22,
                  horizontalPadding,
                  24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 46,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Survey Details',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const _FieldLabel(label: 'Survey Date', required: true),
                      const SizedBox(height: 8),
                      const _SurveyField(
                        value: '14 Nov 2026',
                        icon: Icons.calendar_today_outlined,
                      ),
                      const SizedBox(height: 16),
                      const _FieldLabel(
                        label: 'Location / Port',
                        required: true,
                      ),
                      const SizedBox(height: 8),
                      const _SurveyField(
                        value: 'Mumbai',
                        icon: Icons.keyboard_arrow_down_rounded,
                      ),
                      const SizedBox(height: 16),
                      const _FieldLabel(label: 'Survey Type', required: true),
                      const SizedBox(height: 8),
                      const _SurveyField(
                        value: 'Draft Survey',
                        icon: Icons.keyboard_arrow_down_rounded,
                      ),
                      const SizedBox(height: 16),
                      const _FieldLabel(
                        label: 'Cargo Uplift as per B/L (Optional)',
                      ),
                      const SizedBox(height: 8),
                      const _SurveyField(
                        value: '65,000 MT',
                        icon: Icons.receipt_long_outlined,
                      ),
                      const SizedBox(height: 16),
                      const _FieldLabel(
                        label: 'Cargo Figure as per Shore Scale (Optional)',
                      ),
                      const SizedBox(height: 8),
                      const _SurveyField(
                        value: '65,190 MT',
                        icon: Icons.scale_outlined,
                      ),
                      const SizedBox(height: 16),
                      const _FieldLabel(label: 'Remarks (Optional)'),
                      const SizedBox(height: 8),
                      const _RemarksField(),
                      SizedBox(height: isCompact ? 36 : 48),
                      const _StartCaptureButton(),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        children: required
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Color(0xFFD92D20)),
                ),
              ]
            : null,
      ),
    );
  }
}

class _SurveyField extends StatelessWidget {
  const _SurveyField({required this.value, required this.icon});

  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(icon, color: AppColors.primaryNavy, size: 22),
        ],
      ),
    );
  }
}

class _RemarksField extends StatelessWidget {
  const _RemarksField();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'Pre-loading survey',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

class _StartCaptureButton extends StatelessWidget {
  const _StartCaptureButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: FilledButton(
        onPressed: () => context.pushNamed(RouteNames.captureDrafts),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.referenceActionBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: const Text(
          'Start Capture',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
