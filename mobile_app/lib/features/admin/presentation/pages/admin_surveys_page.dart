import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';

class AdminSurveysPage extends StatefulWidget {
  const AdminSurveysPage({super.key});

  @override
  State<AdminSurveysPage> createState() => _AdminSurveysPageState();
}

class _AdminSurveysPageState extends State<AdminSurveysPage> {
  static const Color navySidebar = Color(0xFF0B2545);
  static const Color navyDark = Color(0xFF071A30);
  static const Color actionBlue = Color(0xFF1363DF);
  static const Color canvasBg = Color(0xFFF4F7FA);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color borderSlate = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color badgeGreenBg = Color(0xFFDCFCE7);
  static const Color badgeGreenText = Color(0xFF15803D);
  static const Color badgeAmberBg = Color(0xFFFEF3C7);
  static const Color badgeAmberText = Color(0xFFB45309);

  final TextEditingController _searchController = TextEditingController();
  String _selectedStatusFilter = 'ALL';
  String _selectedVesselFilter = 'ALL';
  String _searchQuery = '';
  String _selectedSurveyId = 'SUR-2026-0114-001';

  final List<Map<String, dynamic>> _surveys = [
    {
      'id': 'SUR-2026-0114-001',
      'shipName': 'MV Ocean Star',
      'imo': '9823456',
      'port': 'Mumbai Port',
      'surveyor': 'Capt. R. Sharma',
      'surveyType': 'Pre-Loading',
      'density': '1.023 t/m³',
      'date': '14 Nov 2026',
      'badge': '1 Manual Override',
      'isFlagged': true,
      'marks': [
        {
          'name': 'Forward Port (FP)',
          'ocr': '9.40 m',
          'conf': '98%',
          'final': '9.40 m',
          'isMatch': true,
          'thumb': '9.4',
        },
        {
          'name': 'Forward Starboard (FS)',
          'ocr': '9.42 m',
          'conf': '96%',
          'final': '9.42 m',
          'isMatch': true,
          'thumb': '9.4',
        },
        {
          'name': 'Aft Port (AP)',
          'ocr': '9.50 m',
          'conf': '79%',
          'final': '9.55 m',
          'isMatch': false,
          'thumb': '9.5',
          'note': 'Wave glare on 9.5m mark, verified visually',
        },
        {
          'name': 'Aft Starboard (AS)',
          'ocr': '9.58 m',
          'conf': '95%',
          'final': '9.58 m',
          'isMatch': true,
          'thumb': '9.6',
        },
      ],
      'calc': {
        'midship': '9.48 m / 9.50 m',
        'mean': '9.49 m',
        'trim': '0.15 m',
        'disp': '72,380 / 65,280 MT',
      },
      'fin': {'bl': 65000, 'draft': 65280, 'shore': 65190},
    },
    {
      'id': 'SUR-2026-0110-002',
      'shipName': 'MV Sea Horizon',
      'imo': '9745612',
      'port': 'Kandla Port',
      'surveyor': 'Capt. A. Verma',
      'surveyType': 'Post-Discharge',
      'density': '1.025 t/m³',
      'date': '10 Nov 2026',
      'badge': 'Survey Verified (98%)',
      'isFlagged': false,
      'marks': [
        {
          'name': 'Forward Port (FP)',
          'ocr': '7.80 m',
          'conf': '98%',
          'final': '7.80 m',
          'isMatch': true,
          'thumb': '7.8',
        },
        {
          'name': 'Forward Starboard (FS)',
          'ocr': '7.82 m',
          'conf': '97%',
          'final': '7.82 m',
          'isMatch': true,
          'thumb': '7.8',
        },
        {
          'name': 'Aft Port (AP)',
          'ocr': '8.15 m',
          'conf': '99%',
          'final': '8.15 m',
          'isMatch': true,
          'thumb': '8.1',
        },
        {
          'name': 'Aft Starboard (AS)',
          'ocr': '8.18 m',
          'conf': '98%',
          'final': '8.18 m',
          'isMatch': true,
          'thumb': '8.2',
        },
      ],
      'calc': {
        'midship': '7.98 m / 8.00 m',
        'mean': '7.99 m',
        'trim': '0.35 m',
        'disp': '58,400 / 46,300 MT',
      },
      'fin': {'bl': 46700, 'draft': 46300, 'shore': 46450},
    },
    {
      'id': 'SUR-2026-1105-003',
      'shipName': 'MV Blue Ridge',
      'imo': '9657321',
      'port': 'JNPT Port',
      'surveyor': 'Capt. R. Sharma',
      'surveyType': 'Interim Check',
      'density': '1.021 t/m³',
      'date': '05 Nov 2026',
      'badge': 'Survey Verified (96%)',
      'isFlagged': false,
      'marks': [
        {
          'name': 'Forward Port (FP)',
          'ocr': '10.10 m',
          'conf': '96%',
          'final': '10.10 m',
          'isMatch': true,
          'thumb': '10.1',
        },
        {
          'name': 'Forward Starboard (FS)',
          'ocr': '10.12 m',
          'conf': '97%',
          'final': '10.12 m',
          'isMatch': true,
          'thumb': '10.1',
        },
        {
          'name': 'Aft Port (AP)',
          'ocr': '10.30 m',
          'conf': '95%',
          'final': '10.30 m',
          'isMatch': true,
          'thumb': '10.3',
        },
        {
          'name': 'Aft Starboard (AS)',
          'ocr': '10.32 m',
          'conf': '96%',
          'final': '10.32 m',
          'isMatch': true,
          'thumb': '10.3',
        },
      ],
      'calc': {
        'midship': '10.20 m / 10.22 m',
        'mean': '10.21 m',
        'trim': '0.20 m',
        'disp': '81,200 / 72,100 MT',
      },
      'fin': {'bl': 72000, 'draft': 72100, 'shore': 72040},
    },
    {
      'id': 'SUR-2026-1102-004',
      'shipName': 'MV Global Pearl',
      'imo': '9812277',
      'port': 'Chennai Port',
      'surveyor': 'Capt. S. Nair',
      'surveyType': 'Final Survey',
      'density': '1.024 t/m³',
      'date': '02 Nov 2026',
      'badge': 'Manual Override',
      'isFlagged': true,
      'marks': [
        {
          'name': 'Forward Port (FP)',
          'ocr': '8.90 m',
          'conf': '82%',
          'final': '8.95 m',
          'isMatch': false,
          'thumb': '8.9',
          'note': 'Harbor chop shadow obscured 0.95 line',
        },
        {
          'name': 'Forward Starboard (FS)',
          'ocr': '8.92 m',
          'conf': '94%',
          'final': '8.92 m',
          'isMatch': true,
          'thumb': '8.9',
        },
        {
          'name': 'Aft Port (AP)',
          'ocr': '9.20 m',
          'conf': '97%',
          'final': '9.20 m',
          'isMatch': true,
          'thumb': '9.2',
        },
        {
          'name': 'Aft Starboard (AS)',
          'ocr': '9.22 m',
          'conf': '96%',
          'final': '9.22 m',
          'isMatch': true,
          'thumb': '9.2',
        },
      ],
      'calc': {
        'midship': '9.07 m / 9.08 m',
        'mean': '9.07 m',
        'trim': '0.28 m',
        'disp': '68,900 / 59,200 MT',
      },
      'fin': {'bl': 59650, 'draft': 59200, 'shore': 59310},
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredSurveys {
    return _surveys.where((s) {
      if (_selectedStatusFilter == 'VERIFIED' && s['isFlagged'] == true) {
        return false;
      }
      if (_selectedStatusFilter == 'FLAGGED' && s['isFlagged'] != true) {
        return false;
      }
      if (_selectedVesselFilter != 'ALL' &&
          s['shipName'] != _selectedVesselFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchId = s['id'].toString().toLowerCase().contains(q);
        final matchShip = s['shipName'].toString().toLowerCase().contains(q);
        final matchImo = s['imo'].toString().toLowerCase().contains(q);
        final matchSurveyor = s['surveyor'].toString().toLowerCase().contains(
          q,
        );
        if (!matchId && !matchShip && !matchImo && !matchSurveyor) return false;
      }
      return true;
    }).toList();
  }

  Map<String, dynamic> get _currentSurvey {
    return _surveys.firstWhere(
      (s) => s['id'] == _selectedSurveyId,
      orElse: () => _surveys.first,
    );
  }

  void _showNotification(
    String title,
    String message, {
    bool isSuccess = true,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.info,
              color: isSuccess ? badgeGreenText : actionBlue,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$title: $message',
                style: const TextStyle(
                  color: textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isSuccess ? badgeGreenBg : surfaceWhite,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: borderSlate),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasBg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth >= 960;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLargeScreen) _buildSidebar(),
              Expanded(
                child: Column(
                  children: [
                    _buildHeaderBar(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1440),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildToolbarCard(),
                                const SizedBox(height: 20),
                                _buildMasterDetailSplit(
                                  constraints.maxWidth >= 1050,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: navySidebar,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [actionBlue, navyDark],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Icon(
                    Icons.directions_boat_filled,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vessel Draft Survey',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'ADMIN PORTAL',
                        style: TextStyle(
                          color: Color(0xFF93C5FD),
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              children: [
                _buildNavItem(
                  'Dashboard',
                  Icons.space_dashboard_outlined,
                  false,
                  onTap: () {
                    context.goNamed(RouteNames.adminDashboard);
                  },
                ),
                _buildNavItem(
                  'Fleet / Ships',
                  Icons.directions_boat_outlined,
                  false,
                  onTap: () {
                    context.goNamed(RouteNames.adminFleet);
                  },
                ),
                _buildNavItem(
                  'Stability & Calibration',
                  Icons.balance_outlined,
                  false,
                  onTap: () {
                    context.goNamed(RouteNames.adminStability);
                  },
                ),
                _buildNavItem(
                  'Surveyors',
                  Icons.badge_outlined,
                  false,
                  onTap: () {
                    context.goNamed(RouteNames.adminSurveyors);
                  },
                ),
                _buildNavItem(
                  'Completed Surveys',
                  Icons.assignment_turned_in_outlined,
                  true,
                  onTap: () {},
                ),
                _buildNavItem(
                  'App & Sync Settings',
                  Icons.settings_outlined,
                  false,
                  onTap: () {
                    _showNotification('Settings', 'App sync settings');
                  },
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F325C),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: const Row(
              children: [
                CircleAvatar(radius: 4, backgroundColor: Color(0xFF22C55E)),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Offline Data Package',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'v2.5 Synced • 145 Surveys Logged',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    String title,
    IconData icon,
    bool isActive, {
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isActive ? actionBlue : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isActive ? Colors.white : const Color(0xFF94A3B8),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    color: isActive ? Colors.white : const Color(0xFFCBD5E1),
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: surfaceWhite,
        border: Border(bottom: BorderSide(color: borderSlate)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Completed Surveys & OCR Audit',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Audit synced field surveys, verify camera OCR readings & export official PDF reports',
                style: TextStyle(fontSize: 12, color: textMuted),
              ),
            ],
          ),
          Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: borderSlate),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.download, size: 16, color: textPrimary),
                label: const Text(
                  'Export CSV Log',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: () => _showNotification(
                  'Export CSV',
                  '145 completed surveys exported to CSV',
                ),
              ),
              const SizedBox(width: 14),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: textMuted),
                onPressed: () => _showNotification(
                  'Notifications',
                  '7 manual overrides awaiting review',
                ),
              ),
              const SizedBox(width: 10),
              const CircleAvatar(
                radius: 17,
                backgroundColor: navySidebar,
                child: Text(
                  'AU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolbarCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSlate),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 300,
                height: 40,
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: const TextStyle(fontSize: 13, color: textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search Survey ID, Vessel, IMO...',
                    hintStyle: const TextStyle(fontSize: 12, color: textMuted),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 18,
                      color: textMuted,
                    ),
                    contentPadding: EdgeInsets.zero,
                    filled: true,
                    fillColor: canvasBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: borderSlate),
                    ),
                  ),
                ),
              ),
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: canvasBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderSlate),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedVesselFilter,
                    items: const [
                      DropdownMenuItem(
                        value: 'ALL',
                        child: Text(
                          'All Vessels',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'MV Ocean Star',
                        child: Text(
                          'MV Ocean Star',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'MV Sea Horizon',
                        child: Text(
                          'MV Sea Horizon',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'MV Blue Ridge',
                        child: Text(
                          'MV Blue Ridge',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'MV Global Pearl',
                        child: Text(
                          'MV Global Pearl',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedVesselFilter = val);
                      }
                    },
                  ),
                ),
              ),
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: canvasBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderSlate),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: textMuted),
                    SizedBox(width: 8),
                    Text(
                      '01 Nov 2026 – 30 Nov 2026',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              _buildFilterPill('All Surveys (145)', 'ALL'),
              _buildFilterPill('Survey Verified (138)', 'VERIFIED'),
              _buildFilterPill('Manual Override Flagged (7)', 'FLAGGED'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, String key) {
    final isSelected = _selectedStatusFilter == key;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _selectedStatusFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? actionBlue : canvasBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? actionBlue : borderSlate),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildMasterDetailSplit(bool isWide) {
    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: _buildSurveysList()),
          const SizedBox(width: 20),
          Expanded(flex: 7, child: _buildAuditInspector()),
        ],
      );
    } else {
      return Column(
        children: [
          _buildSurveysList(),
          const SizedBox(height: 20),
          _buildAuditInspector(),
        ],
      );
    }
  }

  Widget _buildSurveysList() {
    final list = _filteredSurveys;

    return Container(
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSlate),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Synced Field Surveys',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                Text(
                  'SYNCED LOGS',
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                    color: textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: borderSlate),
          ...list.map((s) {
            final isSelected = s['id'] == _selectedSurveyId;
            final isFlagged = s['isFlagged'] == true;

            return InkWell(
              onTap: () {
                setState(() => _selectedSurveyId = s['id'] as String);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFEFF6FF) : surfaceWhite,
                  border: Border(
                    bottom: const BorderSide(color: Color(0xFFF1F5F9)),
                    left: BorderSide(
                      color: isSelected ? actionBlue : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s['id'] as String,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? actionBlue : textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isFlagged ? badgeAmberBg : badgeGreenBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            s['badge'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isFlagged
                                  ? badgeAmberText
                                  : badgeGreenText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${s['shipName']} • IMO: ${s['imo']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${s['port']} • ${s['surveyor']}',
                      style: const TextStyle(fontSize: 11, color: textMuted),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s['date'] as String,
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: textMuted,
                          ),
                        ),
                        const Text(
                          'View Details →',
                          style: TextStyle(
                            fontSize: 11,
                            color: actionBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAuditInspector() {
    final s = _currentSurvey;
    final marks = s['marks'] as List<dynamic>;
    final calc = s['calc'] as Map<String, dynamic>;

    return Container(
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSlate),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          s['id'] as String,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          s['shipName'] as String,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: actionBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Surveyor: ${s['surveyor']} • Port: ${s['port']} • Type: ${s['surveyType']} • Density: ${s['density']}',
                      style: const TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ],
                ),
                Row(
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: badgeGreenText,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Approve Audit'),
                      onPressed: () => _showNotification(
                        'Approved',
                        'Survey ${s['id']} audit officially approved',
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: actionBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.download, size: 16),
                      label: const Text('Download PDF'),
                      onPressed: () => _showNotification(
                        'Download PDF',
                        'Generating report for ${s['id']}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: borderSlate),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Section A • Visual Camera & OCR Verification Grid',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.1,
                  children: marks.map((m) {
                    final isMatch = m['isMatch'] == true;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: !isMatch
                            ? const Color(0xFFFFFDF9)
                            : surfaceWhite,
                        border: Border.all(
                          color: !isMatch
                              ? const Color(0xFFF59E0B)
                              : borderSlate,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                m['name'] as String,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: isMatch ? badgeGreenBg : badgeAmberBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  isMatch ? 'Exact Match' : 'Manual Edit',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isMatch
                                        ? badgeGreenText
                                        : badgeAmberText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF1E293B),
                                      Color(0xFF991B1B),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: Text(
                                    m['thumb'] as String,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'OCR Reading: ${m['ocr']} (${m['conf']})',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontFamily: 'monospace',
                                        color: actionBlue,
                                      ),
                                    ),
                                    Text(
                                      'Final Saved: ${m['final']}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.bold,
                                        color: isMatch
                                            ? badgeGreenText
                                            : badgeAmberText,
                                      ),
                                    ),
                                    if (m['note'] != null)
                                      Text(
                                        'Note: ${m['note']}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF92400E),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                const Text(
                  'Section B • Stability Booklet Calculation Summary',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderSlate),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricTile(
                              'AUTO MIDSHIP (MP/MS)',
                              calc['midship'] as String,
                            ),
                          ),
                          Expanded(
                            child: _buildMetricTile(
                              'TRUE MEAN DRAFT',
                              calc['mean'] as String,
                              isBlue: true,
                            ),
                          ),
                          Expanded(
                            child: _buildMetricTile(
                              'TRIM (AFT)',
                              calc['trim'] as String,
                            ),
                          ),
                          Expanded(
                            child: _buildMetricTile(
                              'NET DISP / DWT',
                              calc['disp'] as String,
                              isBlue: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: borderSlate),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Dual cryptographic timestamp hash: SHA256:7b91..fa42',
                            style: TextStyle(
                              fontSize: 11,
                              color: textMuted,
                              fontFamily: 'monospace',
                            ),
                          ),
                          InkWell(
                            onTap: () => _showNotification(
                              'Calculation Sheet',
                              'Full hydrostatic calculation sheet loaded',
                            ),
                            child: const Text(
                              'View Full Stability Calculation Sheet →',
                              style: TextStyle(
                                fontSize: 11,
                                color: actionBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildFinancialSection(s['fin'] as Map<String, dynamic>),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialSection(Map<String, dynamic> fin) {
    final int bl = fin['bl'] as int;
    final int draft = fin['draft'] as int;
    final int shore = fin['shore'] as int;
    final int diff = draft - bl;
    final double pct = bl > 0 ? (diff / bl) * 100 : 0.0;
    final bool isOverLimit = pct.abs() > 0.5;
    final String sign = diff >= 0 ? '+' : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Section C • Cargo & Financial Reconciliation',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderSlate),
          ),
          child: Row(
            children: [
              Expanded(child: _buildMetricTile('CARGO UPLIFT (B/L)', '$bl MT')),
              Expanded(
                child: _buildMetricTile(
                  'CARGO (DRAFT SURVEY)',
                  '$draft MT',
                  isBlue: true,
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isOverLimit
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isOverLimit
                          ? const Color(0xFFFECACA)
                          : const Color(0xFFBBF7D0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DISCREPANCY (B/L VS DRAFT)',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: isOverLimit
                              ? const Color(0xFF991B1B)
                              : const Color(0xFF166534),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$sign$diff MT ($sign${pct.toStringAsFixed(2)}%)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          color: isOverLimit
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _buildMetricTile('CARGO (SHORE SCALE)', '$shore MT'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value, {bool isBlue = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderSlate),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
              color: isBlue ? actionBlue : textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
