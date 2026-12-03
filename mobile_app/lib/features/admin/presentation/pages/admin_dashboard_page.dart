import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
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

  int _selectedNavIndex = 0;
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _allSurveys = [
    {
      'id': 'SUR-2026-0114-001',
      'shipName': 'MV Ocean Star',
      'imo': '9823456',
      'port': 'Mumbai Port, IN',
      'surveyor': 'Capt. R. Sharma',
      'meanDraft': '9.49 m',
      'displacement': '72,380 MT',
      'status': 'Survey Verified',
      'confidence': '98%',
      'isVerified': true,
      'syncedTime': '14 Nov 2026, 10:24 AM',
    },
    {
      'id': 'SUR-2026-0114-002',
      'shipName': 'Pacific Titan',
      'imo': '9745120',
      'port': 'Singapore Port, SG',
      'surveyor': 'Eng. Alex Wong',
      'meanDraft': '11.20 m',
      'displacement': '84,150 MT',
      'status': 'Survey Verified',
      'confidence': '96%',
      'isVerified': true,
      'syncedTime': '14 Nov 2026, 08:15 AM',
    },
    {
      'id': 'SUR-2026-0113-009',
      'shipName': 'Nordic Pioneer',
      'imo': '9882314',
      'port': 'Rotterdam, NL',
      'surveyor': 'Capt. J. Van Dijk',
      'meanDraft': '8.65 m',
      'displacement': '58,920 MT',
      'status': 'Manual Edit',
      'confidence': 'Override',
      'isVerified': false,
      'syncedTime': '13 Nov 2026, 18:40 PM',
    },
    {
      'id': 'SUR-2026-0113-007',
      'shipName': 'Atlantic Voyager',
      'imo': '9651042',
      'port': 'Dubai, AE',
      'surveyor': 'Capt. S. Al-Mansoori',
      'meanDraft': '10.15 m',
      'displacement': '76,200 MT',
      'status': 'Survey Verified',
      'confidence': '99%',
      'isVerified': true,
      'syncedTime': '13 Nov 2026, 14:10 PM',
    },
    {
      'id': 'SUR-2026-0112-004',
      'shipName': 'Baltic Explorer',
      'imo': '9912048',
      'port': 'Hamburg, DE',
      'surveyor': 'Capt. K. Weber',
      'meanDraft': '7.80 m',
      'displacement': '48,110 MT',
      'status': 'Manual Edit',
      'confidence': 'Override',
      'isVerified': false,
      'syncedTime': '12 Nov 2026, 16:30 PM',
    },
    {
      'id': 'SUR-2026-0112-001',
      'shipName': 'Sea Horizon',
      'imo': '9632881',
      'port': 'Colombo, LK',
      'surveyor': 'Capt. D. Perera',
      'meanDraft': '9.82 m',
      'displacement': '71,400 MT',
      'status': 'Survey Verified',
      'confidence': '97%',
      'isVerified': true,
      'syncedTime': '12 Nov 2026, 09:05 AM',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredSurveys {
    return _allSurveys.where((survey) {
      if (_selectedFilter == 'Verified' && !survey['isVerified']) return false;
      if (_selectedFilter == 'Manual Override Flagged' &&
          survey['isVerified']) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchShip = survey['shipName'].toString().toLowerCase().contains(
          query,
        );
        final matchImo = survey['imo'].toString().toLowerCase().contains(query);
        final matchId = survey['id'].toString().toLowerCase().contains(query);
        final matchPort = survey['port'].toString().toLowerCase().contains(
          query,
        );
        final matchSurveyor = survey['surveyor']
            .toString()
            .toLowerCase()
            .contains(query);
        if (!matchShip &&
            !matchImo &&
            !matchId &&
            !matchPort &&
            !matchSurveyor) {
          return false;
        }
      }
      return true;
    }).toList();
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
              color: isSuccess ? const Color(0xFF15803D) : actionBlue,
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
        backgroundColor: isSuccess ? const Color(0xFFDCFCE7) : surfaceWhite,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: borderSlate),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showReportDialog(Map<String, dynamic> survey) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            const Icon(Icons.description_outlined, color: actionBlue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Survey Report: ${survey['id']}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReportRow(
                'Vessel Name',
                '${survey['shipName']} (IMO: ${survey['imo']})',
              ),
              _buildReportRow('Survey Location', survey['port'] as String),
              _buildReportRow('Surveyor', survey['surveyor'] as String),
              _buildReportRow('Mean Draft', survey['meanDraft'] as String),
              _buildReportRow('Displacement', survey['displacement'] as String),
              _buildReportRow(
                'OCR Audit Status',
                survey['isVerified'] == true
                    ? 'Survey Verified (98% confidence)'
                    : 'Manual Override by Surveyor',
              ),
              _buildReportRow('Sync Timestamp', survey['syncedTime'] as String),
              const Divider(height: 24, color: borderSlate),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: badgeGreenBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified, color: badgeGreenText, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Digitally authenticated with dual cryptographic hash & hydrostatic table cross-verification.',
                        style: TextStyle(
                          fontSize: 12,
                          color: badgeGreenText,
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: textMuted)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: actionBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Download Signed PDF'),
            onPressed: () {
              Navigator.pop(ctx);
              _showNotification(
                'Export Complete',
                'Downloaded report for ${survey['id']}',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
          ),
        ],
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
                                _buildKpiRow(),
                                const SizedBox(height: 20),
                                _buildDataTableCard(),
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
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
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
                        letterSpacing: -0.2,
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
                          letterSpacing: 0.8,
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
                _buildNavItem(0, 'Dashboard', Icons.space_dashboard_outlined),
                _buildNavItem(
                  1,
                  'Fleet / Ships',
                  Icons.directions_boat_outlined,
                ),
                _buildNavItem(
                  2,
                  'Stability & Calibration',
                  Icons.balance_outlined,
                ),
                _buildNavItem(3, 'Surveyors', Icons.badge_outlined),
                _buildNavItem(
                  4,
                  'Completed Surveys',
                  Icons.assignment_turned_in_outlined,
                ),
                _buildNavItem(
                  5,
                  'App & Sync Settings',
                  Icons.settings_outlined,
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
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF22C55E),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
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
                      SizedBox(height: 2),
                      Text(
                        'v2.5 Synced & Live',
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

  Widget _buildNavItem(int index, String title, IconData icon) {
    final isActive = _selectedNavIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            if (index == 1) {
              context.goNamed(RouteNames.adminFleet);
            } else if (index == 2) {
              context.goNamed(RouteNames.adminStability);
            } else if (index == 3) {
              context.goNamed(RouteNames.adminSurveyors);
            } else if (index == 4) {
              context.goNamed(RouteNames.adminSurveys);
            } else {
              setState(() {
                _selectedNavIndex = index;
              });
            }
          },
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
                'Dashboard',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Overview of fleet, stability configurations & field surveys',
                style: TextStyle(fontSize: 12, color: textMuted),
              ),
            ],
          ),

          Row(
            children: [
              SizedBox(
                width: 280,
                height: 38,
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  style: const TextStyle(fontSize: 13, color: textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search ship name, IMO, or Survey ID...',
                    hintStyle: const TextStyle(fontSize: 12, color: textMuted),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 18,
                      color: textMuted,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    filled: true,
                    fillColor: canvasBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: borderSlate),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: borderSlate),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              Stack(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_none,
                      color: textMuted,
                    ),
                    onPressed: () {
                      _showNotification(
                        'Notifications',
                        'All 24 vessel configurations are up to date.',
                      );
                    },
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              InkWell(
                onTap: () {
                  _showNotification(
                    'Admin Profile',
                    'Logged in as Chief Maritime Surveyor',
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: navySidebar,
                      child: const Text(
                        'AU',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin User',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          'Super Admin',
                          style: TextStyle(fontSize: 11, color: textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        if (isWide) {
          return Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  title: 'Total Registered Ships',
                  value: '24',
                  subtext: '22 Stability Configured, 2 Pending',
                  icon: Icons.directions_boat,
                  iconColor: actionBlue,
                  iconBg: const Color(0xFFEFF6FF),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildKpiCard(
                  title: 'Active Surveyors',
                  value: '12',
                  subtext: '9 Online, 3 Offline at Sea',
                  icon: Icons.groups,
                  iconColor: const Color(0xFF0284C7),
                  iconBg: const Color(0xFFF0F9FF),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildKpiCard(
                  title: 'Surveys This Month',
                  value: '145',
                  subtext: '+18% vs last month',
                  icon: Icons.check_circle_outline,
                  iconColor: badgeGreenText,
                  iconBg: badgeGreenBg,
                  isPositiveSubtext: true,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildKpiCard(
                  title: 'Pending Sync / OCR Flags',
                  value: '3',
                  subtext: 'Manual overrides requiring review',
                  icon: Icons.warning_amber_rounded,
                  iconColor: badgeAmberText,
                  iconBg: badgeAmberBg,
                ),
              ),
            ],
          );
        } else {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      title: 'Total Registered Ships',
                      value: '24',
                      subtext: '22 Configured, 2 Pending',
                      icon: Icons.directions_boat,
                      iconColor: actionBlue,
                      iconBg: const Color(0xFFEFF6FF),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildKpiCard(
                      title: 'Active Surveyors',
                      value: '12',
                      subtext: '9 Online, 3 Offline',
                      icon: Icons.groups,
                      iconColor: const Color(0xFF0284C7),
                      iconBg: const Color(0xFFF0F9FF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      title: 'Surveys This Month',
                      value: '145',
                      subtext: '+18% vs last month',
                      icon: Icons.check_circle_outline,
                      iconColor: badgeGreenText,
                      iconBg: badgeGreenBg,
                      isPositiveSubtext: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildKpiCard(
                      title: 'Pending Sync Flags',
                      value: '3',
                      subtext: 'Overrides requiring review',
                      icon: Icons.warning_amber_rounded,
                      iconColor: badgeAmberText,
                      iconBg: badgeAmberBg,
                    ),
                  ),
                ],
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtext,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    bool isPositiveSubtext = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSlate),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            offset: const Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textMuted,
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtext,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isPositiveSubtext ? FontWeight.w600 : FontWeight.w400,
              color: isPositiveSubtext ? badgeGreenText : textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataTableCard() {
    final surveys = _filteredSurveys;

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
                Row(
                  children: [
                    const Text(
                      'Recent Synced Surveys',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(width: 16),

                    _buildFilterPill('All'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Verified'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Manual Override Flagged'),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    _showNotification(
                      'Full Archive',
                      'Showing all historical surveys in fleet repository.',
                    );
                  },
                  child: const Row(
                    children: [
                      Text(
                        'View All Surveys',
                        style: TextStyle(
                          color: actionBlue,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 14, color: actionBlue),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: borderSlate),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 1100),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF8FAFC),
                ),
                headingTextStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: textMuted,
                  letterSpacing: 0.5,
                ),
                dataTextStyle: const TextStyle(
                  fontSize: 13,
                  color: textPrimary,
                ),
                horizontalMargin: 24,
                columnSpacing: 24,
                columns: const [
                  DataColumn(label: Text('SURVEY ID')),
                  DataColumn(label: Text('VESSEL NAME & IMO')),
                  DataColumn(label: Text('PORT / LOCATION')),
                  DataColumn(label: Text('SURVEYOR')),
                  DataColumn(label: Text('MEAN DRAFT & DISPLACEMENT')),
                  DataColumn(label: Text('OCR AUDIT STATUS')),
                  DataColumn(label: Text('SYNCED TIME')),
                  DataColumn(label: Text('ACTIONS')),
                ],
                rows: surveys.map((s) {
                  final isVerified = s['isVerified'] == true;
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          s['id'] as String,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                            fontSize: 12,
                          ),
                        ),
                      ),

                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              s['shipName'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'IMO: ${s['imo']}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontFamily: 'monospace',
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                      DataCell(Text(s['port'] as String)),

                      DataCell(Text(s['surveyor'] as String)),

                      DataCell(
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${s['meanDraft']}  ',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              TextSpan(
                                text: '|  ${s['displacement']}',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isVerified ? badgeGreenBg : badgeAmberBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isVerified
                                    ? Icons.check_circle
                                    : Icons.edit_note,
                                size: 14,
                                color: isVerified
                                    ? badgeGreenText
                                    : badgeAmberText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isVerified
                                    ? 'Survey Verified (98%)'
                                    : 'Manual Edit',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isVerified
                                      ? badgeGreenText
                                      : badgeAmberText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      DataCell(
                        Text(
                          s['syncedTime'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            color: textMuted,
                          ),
                        ),
                      ),

                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () => _showReportDialog(s),
                              child: const Text(
                                'View Report',
                                style: TextStyle(
                                  color: actionBlue,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(
                                Icons.picture_as_pdf_outlined,
                                size: 18,
                                color: textMuted,
                              ),
                              tooltip: 'Download PDF',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                _showNotification(
                                  'Download PDF',
                                  'Generating PDF for ${s['id']}...',
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          if (surveys.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'No matching surveys found.',
                  style: TextStyle(color: textMuted, fontSize: 14),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String filterName) {
    final isSelected = _selectedFilter == filterName;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          setState(() {
            _selectedFilter = filterName;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? actionBlue : canvasBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? actionBlue : borderSlate),
          ),
          child: Text(
            filterName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
