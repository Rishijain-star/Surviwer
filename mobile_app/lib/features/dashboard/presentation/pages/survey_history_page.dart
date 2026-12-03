import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_database/database_provider.dart';

class SurveyHistoryPage extends ConsumerStatefulWidget {
  const SurveyHistoryPage({
    required this.vesselId,
    required this.vesselName,
    super.key,
  });

  final String vesselId;
  final String vesselName;

  @override
  ConsumerState<SurveyHistoryPage> createState() => _SurveyHistoryPageState();
}

class _SurveyHistoryPageState extends ConsumerState<SurveyHistoryPage> {
  List<Map<String, dynamic>> _surveys = const [];
  bool _loading = true;
  String _search = '';
  bool _ascending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>(
            '/api/v1/surveys',
            queryParameters: {
              'vessel_id': widget.vesselId,
              'per_page': 100,
              'sort': _ascending ? 'asc' : 'desc',
              if (_search.trim().isNotEmpty) 'search': _search.trim(),
            },
          );
      final list = (response.data?['data'] as List<dynamic>?) ?? const [];
      if (mounted) {
        setState(() {
          _surveys = list.whereType<Map<String, dynamic>>().toList();
          _loading = false;
        });
      }
    } catch (_) {
      try {
        final rows = await ref
            .read(appDatabaseProvider)
            .select(ref.read(appDatabaseProvider).surveyRecords)
            .get();
        final local = rows
            .where((row) => row.shipId == widget.vesselId)
            .map((row) => jsonDecode(row.payloadJson))
            .whereType<Map<String, dynamic>>()
            .toList();
        if (mounted) {
          setState(() {
            _surveys = local;
            _loading = false;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        title: Text('${widget.vesselName} History'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          IconButton(
            onPressed: () {
              setState(() => _ascending = !_ascending);
              _load();
            },
            tooltip: _ascending ? 'Newest first' : 'Oldest first',
            icon: Icon(_ascending ? Icons.arrow_upward : Icons.arrow_downward),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              onChanged: (value) {
                setState(() => _search = value);
                _load();
              },
              decoration: const InputDecoration(
                hintText: 'Search port or survey type',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_surveys.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No surveys found for this ship.')),
              )
            else
              ..._surveys.map(
                (survey) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.assignment_outlined),
                    ),
                    title: Text(
                      (survey['survey_type'] ?? 'Draft Survey').toString(),
                    ),
                    subtitle: Text(
                      '${survey['survey_date'] ?? '—'} • ${survey['port'] ?? '—'}',
                    ),
                    trailing: Text((survey['status'] ?? 'draft').toString()),
                    onTap: () => context.pushNamed(
                      RouteNames.surveyDetails,
                      extra: survey,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
