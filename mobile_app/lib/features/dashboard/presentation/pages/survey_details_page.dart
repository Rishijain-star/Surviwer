import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/theme/app_colors.dart';

class SurveyDetailsPage extends StatelessWidget {
  const SurveyDetailsPage({super.key, required this.survey});

  final Map<String, dynamic> survey;

  @override
  Widget build(BuildContext context) {
    final vessel = survey['vessel'] as Map<String, dynamic>? ?? const {};
    final vesselName = vessel['name'] ?? survey['ship_name'] ?? '—';
    final imo = vessel['imo_number'] ?? survey['imo'] ?? '—';
    final calculations =
        survey['calculation_results'] as Map<String, dynamic>? ?? const {};
    final rows = <MapEntry<String, String>>[
      MapEntry('Survey ID', '${survey['id'] ?? '—'}'),
      MapEntry('Vessel', '$vesselName'),
      MapEntry('IMO', '$imo'),
      MapEntry('Port', '${survey['port'] ?? '—'}'),
      MapEntry('Date', '${survey['survey_date'] ?? '—'}'),
      MapEntry('Survey type', '${survey['survey_type'] ?? '—'}'),
      MapEntry('Status', '${survey['status'] ?? '—'}'),
      MapEntry(
        'Mean draft',
        '${calculations['quarter_mean_draft_m'] ?? '—'} m',
      ),
      MapEntry(
        'Final displacement',
        '${calculations['final_displacement_mt'] ?? '—'} MT',
      ),
      MapEntry('Cargo', '${calculations['cargo_mt'] ?? '—'} MT'),
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        title: const Text('Survey Details'),
        actions: [
          IconButton(
            tooltip: 'Copy survey data',
            onPressed: () async {
              final text = rows
                  .map((row) => '${row.key}: ${row.value}')
                  .join('\n');
              await Clipboard.setData(ClipboardData(text: text));
              await SharePlus.instance.share(
                ShareParams(title: 'Survey data', text: text),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Survey data copied for sharing.'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            '$vesselName',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${survey['survey_date'] ?? '—'} • ${survey['port'] ?? '—'}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: rows
                  .map(
                    (row) => ListTile(
                      title: Text(
                        row.key,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      trailing: Text(
                        row.value,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
