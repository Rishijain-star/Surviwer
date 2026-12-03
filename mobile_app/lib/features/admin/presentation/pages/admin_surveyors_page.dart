import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';

class AdminSurveyorsPage extends StatefulWidget {
  const AdminSurveyorsPage({super.key});

  @override
  State<AdminSurveyorsPage> createState() => _AdminSurveyorsPageState();
}

class _AdminSurveyorsPageState extends State<AdminSurveyorsPage> {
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
  String _selectedPortFilter = 'ALL';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _surveyors = [
    {
      'id': 1,
      'code': 'SRV-104',
      'name': 'Capt. Rajesh Sharma',
      'email': 'r.sharma@marine-survey.in',
      'port': 'Mumbai',
      'portFull': 'Mumbai Port • Marine Inspectorate',
      'vessels': 'All Ships (24)',
      'vesselsIsAll': true,
      'isOcrAllowed': true,
      'appVersion': 'iOS v1.4.2',
      'lastSync': '14 Nov, 10:24 AM',
      'status': 'ACTIVE',
      'phone': '+91 98201 44510',
    },
    {
      'id': 2,
      'code': 'SRV-109',
      'name': 'Capt. Amit K. Verma',
      'email': 'a.verma@kandlasurvey.com',
      'port': 'Kandla',
      'portFull': 'Kandla Port • West Coast Marine',
      'vessels': 'MV Ocean Star, +2 more',
      'vesselsIsAll': false,
      'isOcrAllowed': true,
      'appVersion': 'Android v1.4.1',
      'lastSync': '14 Nov, 08:15 AM',
      'status': 'ACTIVE',
      'phone': '+91 98212 90114',
    },
    {
      'id': 3,
      'code': 'SRV-112',
      'name': 'Eng. Suresh Nair',
      'email': 's.nair@jnpt-marine.org',
      'port': 'JNPT',
      'portFull': 'JNPT Nhava Sheva • Port Authority',
      'vessels': 'All Ships (24)',
      'vesselsIsAll': true,
      'isOcrAllowed': false,
      'appVersion': 'iOS v1.4.0',
      'lastSync': '13 Nov, 18:40 PM',
      'status': 'ACTIVE',
      'phone': '+91 98334 11200',
    },
    {
      'id': 4,
      'code': 'SRV-115',
      'name': 'Capt. K. Ramanathan',
      'email': 'k.raman@chennaisurvey.in',
      'port': 'Chennai',
      'portFull': 'Chennai Port • Tamil Nadu Coast',
      'vessels': 'MV Blue Ridge, +1 more',
      'vesselsIsAll': false,
      'isOcrAllowed': true,
      'appVersion': 'Android v1.4.2',
      'lastSync': '13 Nov, 14:10 PM',
      'status': 'ACTIVE',
      'phone': '+91 94440 88219',
    },
    {
      'id': 5,
      'code': 'SRV-098',
      'name': 'Capt. Vikramaditya Rao',
      'email': 'v.rao@mumbai-survey.gov.in',
      'port': 'Mumbai',
      'portFull': 'Mumbai Port • Outer Anchorage',
      'vessels': 'All Ships (24)',
      'vesselsIsAll': true,
      'isOcrAllowed': false,
      'appVersion': 'iOS v1.3.9',
      'lastSync': '10 Nov, 09:30 AM',
      'status': 'SUSPENDED',
      'phone': '+91 98190 22319',
    },
    {
      'id': 6,
      'code': 'SRV-120',
      'name': 'Eng. Deepak Chawla',
      'email': 'd.chawla@kandlamarine.com',
      'port': 'Kandla',
      'portFull': 'Kandla Port • Offshore Ops',
      'vessels': 'MV Sea Horizon',
      'vesselsIsAll': false,
      'isOcrAllowed': true,
      'appVersion': 'Android v1.4.2',
      'lastSync': '12 Nov, 16:30 PM',
      'status': 'ACTIVE',
      'phone': '+91 97120 44812',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredSurveyors {
    return _surveyors.where((s) {
      if (_selectedStatusFilter == 'ACTIVE' && s['status'] != 'ACTIVE') {
        return false;
      }
      if (_selectedStatusFilter == 'SUSPENDED' && s['status'] != 'SUSPENDED') {
        return false;
      }
      if (_selectedPortFilter != 'ALL' &&
          !(s['port'] as String).contains(_selectedPortFilter)) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchName = s['name'].toString().toLowerCase().contains(q);
        final matchCode = s['code'].toString().toLowerCase().contains(q);
        final matchEmail = s['email'].toString().toLowerCase().contains(q);
        final matchPort = s['portFull'].toString().toLowerCase().contains(q);
        if (!matchName && !matchCode && !matchEmail && !matchPort) {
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

  void _openSurveyorDrawer({Map<String, dynamic>? surveyor}) {
    final isEditing = surveyor != null;
    final nameCtrl = TextEditingController(text: surveyor?['name'] ?? '');
    final emailCtrl = TextEditingController(text: surveyor?['email'] ?? '');
    final phoneCtrl = TextEditingController(text: surveyor?['phone'] ?? '+91 ');
    String port = surveyor?['port'] ?? 'Mumbai Port';
    bool isAllVessels = surveyor?['vesselsIsAll'] ?? true;
    bool allowOcr = surveyor?['isOcrAllowed'] ?? true;
    bool requireReason = true;
    bool offlineMode = true;
    String generatedPassword = 'M@r#${1000 + DateTime.now().millisecond}!9k';

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: navySidebar.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, a1, a2) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: surfaceWhite,
            child: SizedBox(
              width: 520,
              height: double.infinity,
              child: StatefulBuilder(
                builder: (context, setDrawerState) {
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          color: surfaceWhite,
                          border: Border(
                            bottom: BorderSide(color: borderSlate),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.badge_outlined,
                                  color: actionBlue,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isEditing
                                      ? 'Edit Surveyor: ${surveyor['name']}'
                                      : 'Add New Surveyor Account',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: textMuted),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildSectionCard(
                                title: 'Section A • Profile & Mobile Login',
                                badge: 'Credentials',
                                children: [
                                  _buildField(
                                    'Full Name & Title *',
                                    nameCtrl,
                                    hint: 'e.g. Capt. Rajesh Sharma',
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildField(
                                          'Email / Username *',
                                          emailCtrl,
                                          hint: 'r.sharma@marine.in',
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildField(
                                          'Phone Number *',
                                          phoneCtrl,
                                          hint: '+91 98201 44510',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Assigned Base Port *',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: borderSlate,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: port.contains('Kandla')
                                                ? 'Kandla Port'
                                                : port.contains('JNPT')
                                                ? 'JNPT Nhava Sheva'
                                                : 'Mumbai Port',
                                            isExpanded: true,
                                            items:
                                                [
                                                  'Mumbai Port',
                                                  'Kandla Port',
                                                  'JNPT Nhava Sheva',
                                                  'Chennai Port',
                                                ].map((p) {
                                                  return DropdownMenuItem(
                                                    value: p,
                                                    child: Text(
                                                      p,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                            onChanged: (val) {
                                              if (val != null) {
                                                setDrawerState(
                                                  () => port = val,
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),

                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: borderSlate),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          generatedPassword,
                                          style: const TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: actionBlue,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            TextButton.icon(
                                              icon: const Icon(
                                                Icons.refresh,
                                                size: 14,
                                              ),
                                              label: const Text(
                                                'Generate',
                                                style: TextStyle(fontSize: 11),
                                              ),
                                              onPressed: () {
                                                setDrawerState(() {
                                                  generatedPassword =
                                                      'M@r#${1000 + DateTime.now().millisecond}!9k';
                                                });
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.copy,
                                                size: 16,
                                                color: actionBlue,
                                              ),
                                              tooltip: 'Copy',
                                              onPressed: () {
                                                Clipboard.setData(
                                                  ClipboardData(
                                                    text: generatedPassword,
                                                  ),
                                                );
                                                _showNotification(
                                                  'Copied',
                                                  'Password copied to clipboard',
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              _buildSectionCard(
                                title:
                                    'Section B • Fleet Vessel Access Control',
                                badge: 'Security',
                                children: [
                                  InkWell(
                                    onTap: () => setDrawerState(
                                      () => isAllVessels = true,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isAllVessels
                                                ? Icons.radio_button_checked
                                                : Icons.radio_button_off,
                                            color: isAllVessels
                                                ? actionBlue
                                                : textMuted,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Grant Access to All Fleet Vessels (24 Ships)',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => setDrawerState(
                                      () => isAllVessels = false,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            !isAllVessels
                                                ? Icons.radio_button_checked
                                                : Icons.radio_button_off,
                                            color: !isAllVessels
                                                ? actionBlue
                                                : textMuted,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Restrict to Specific Authorized Vessels',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (!isAllVessels)
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: borderSlate),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Column(
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.check_box,
                                                color: actionBlue,
                                                size: 18,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'MV Ocean Star - IMO 9823456',
                                                style: TextStyle(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.check_box,
                                                color: actionBlue,
                                                size: 18,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'MV Sea Horizon - IMO 9745612',
                                                style: TextStyle(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.check_box,
                                                color: actionBlue,
                                                size: 18,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'MV Blue Ridge - IMO 9657321',
                                                style: TextStyle(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              _buildSectionCard(
                                title:
                                    'Section C • Field Survey & OCR Governance',
                                badge: 'Audit Rules',
                                bgColor: const Color(0xFFF8FAFC),
                                children: [
                                  SwitchListTile(
                                    value: allowOcr,
                                    activeThumbColor: badgeGreenText,
                                    title: const Text(
                                      'Allow Manual Override of OCR Readings',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: const Text(
                                      'Permit field surveyor to adjust camera draft mark readings',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: textMuted,
                                      ),
                                    ),
                                    onChanged: (val) =>
                                        setDrawerState(() => allowOcr = val),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  const Divider(height: 1, color: borderSlate),
                                  SwitchListTile(
                                    value: requireReason,
                                    activeThumbColor: badgeGreenText,
                                    title: const Text(
                                      'Require Mandatory Comment/Reason on Manual Edit',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: const Text(
                                      'Mandatory audit note explaining lighting/chop conditions',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: textMuted,
                                      ),
                                    ),
                                    onChanged: (val) => setDrawerState(
                                      () => requireReason = val,
                                    ),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  const Divider(height: 1, color: borderSlate),
                                  SwitchListTile(
                                    value: offlineMode,
                                    activeThumbColor: badgeGreenText,
                                    title: const Text(
                                      'Allow Offline Mode Login (Up to 14 Days)',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: const Text(
                                      'Allows surveying offshore anchorage without network',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: textMuted,
                                      ),
                                    ),
                                    onChanged: (val) =>
                                        setDrawerState(() => offlineMode = val),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        decoration: const BoxDecoration(
                          color: surfaceWhite,
                          border: Border(top: BorderSide(color: borderSlate)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: borderSlate),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(color: textPrimary),
                              ),
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: actionBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.send, size: 16),
                              label: const Text('Save & Send Credentials'),
                              onPressed: () {
                                if (nameCtrl.text.isEmpty ||
                                    emailCtrl.text.isEmpty) {
                                  _showNotification(
                                    'Validation',
                                    'Please enter Name and Email',
                                    isSuccess: false,
                                  );
                                  return;
                                }
                                setState(() {
                                  if (isEditing) {
                                    surveyor['name'] = nameCtrl.text;
                                    surveyor['email'] = emailCtrl.text;
                                    surveyor['port'] = port.split(' ')[0];
                                    surveyor['portFull'] =
                                        '$port • Marine Inspectorate';
                                    surveyor['isOcrAllowed'] = allowOcr;
                                    surveyor['vesselsIsAll'] = isAllVessels;
                                  } else {
                                    _surveyors.insert(0, {
                                      'id':
                                          DateTime.now().millisecondsSinceEpoch,
                                      'code':
                                          'SRV-${DateTime.now().millisecond}',
                                      'name': nameCtrl.text,
                                      'email': emailCtrl.text,
                                      'port': port.split(' ')[0],
                                      'portFull': '$port • Marine Inspectorate',
                                      'vessels': isAllVessels
                                          ? 'All Ships (24)'
                                          : 'MV Ocean Star, +2 more',
                                      'vesselsIsAll': isAllVessels,
                                      'isOcrAllowed': allowOcr,
                                      'appVersion': 'Pending Login',
                                      'lastSync': 'Not Synced Yet',
                                      'status': 'ACTIVE',
                                      'phone': phoneCtrl.text,
                                    });
                                  }
                                });
                                Navigator.pop(ctx);
                                _showNotification(
                                  'Saved',
                                  'Surveyor account updated and SMS credentials sent.',
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String badge,
    required List<Widget> children,
    Color? bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor ?? surfaceWhite,
        border: Border.all(color: borderSlate),
        borderRadius: BorderRadius.circular(10),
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
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: actionBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, {String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          style: const TextStyle(fontSize: 13, color: textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: textMuted),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderSlate),
            ),
          ),
        ),
      ],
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
                                _buildSurveyorsTableCard(),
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
                  true,
                  onTap: () {},
                ),
                _buildNavItem(
                  'Completed Surveys',
                  Icons.assignment_turned_in_outlined,
                  false,
                  onTap: () {
                    context.goNamed(RouteNames.adminSurveys);
                  },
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
                        'v2.5 Synced • 10 Active Surveyors',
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
                'Surveyors Management',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Manage field surveyor accounts, vessel access & manual OCR override rules',
                style: TextStyle(fontSize: 12, color: textMuted),
              ),
            ],
          ),
          Row(
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: actionBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                icon: const Icon(Icons.person_add, size: 16),
                label: const Text(
                  '+ Add New Surveyor',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                onPressed: () => _openSurveyorDrawer(),
              ),
              const SizedBox(width: 14),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: textMuted),
                onPressed: () => _showNotification(
                  'Notifications',
                  'All active surveyors synced.',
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
                width: 340,
                height: 40,
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: const TextStyle(fontSize: 13, color: textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search by Surveyor Name, ID, or Port...',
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
                    value: _selectedPortFilter,
                    items: const [
                      DropdownMenuItem(
                        value: 'ALL',
                        child: Text(
                          'All Ports',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Mumbai',
                        child: Text(
                          'Mumbai Port',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Kandla',
                        child: Text(
                          'Kandla Port',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'JNPT',
                        child: Text(
                          'JNPT Nhava Sheva',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Chennai',
                        child: Text(
                          'Chennai Port',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedPortFilter = val);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              _buildFilterPill('All Surveyors (12)', 'ALL'),
              _buildFilterPill('Active (10)', 'ACTIVE'),
              _buildFilterPill('Suspended (2)', 'SUSPENDED'),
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

  Widget _buildSurveyorsTableCard() {
    final surveyorsList = _filteredSurveyors;

    return Container(
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSlate),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 1200),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF8FAFC),
                ),
                headingTextStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: textMuted,
                ),
                horizontalMargin: 20,
                columnSpacing: 24,
                columns: const [
                  DataColumn(label: Text('SURVEYOR PROFILE')),
                  DataColumn(label: Text('BASE PORT / ORG')),
                  DataColumn(label: Text('ASSIGNED VESSELS')),
                  DataColumn(label: Text('MANUAL OCR OVERRIDE')),
                  DataColumn(label: Text('MOBILE APP & LAST SYNC')),
                  DataColumn(label: Text('ACCOUNT STATUS')),
                  DataColumn(label: Text('ACTIONS')),
                ],
                rows: surveyorsList.map((s) {
                  final isActive = s['status'] == 'ACTIVE';
                  final isOcrAllowed = s['isOcrAllowed'] == true;
                  final name = s['name'] as String;
                  final initials = name
                      .replaceAll(RegExp(r'Capt\.|Eng\.'), '')
                      .trim()
                      .split(' ')
                      .map((w) => w[0])
                      .join();

                  return DataRow(
                    cells: [
                      DataCell(
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: navySidebar,
                              child: Text(
                                initials.substring(
                                  0,
                                  initials.length >= 2 ? 2 : 1,
                                ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        s['code'] as String,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontFamily: 'monospace',
                                          fontWeight: FontWeight.bold,
                                          color: actionBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  s['email'] as String,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              s['port'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              (s['portFull'] as String).split('•').last.trim(),
                              style: const TextStyle(
                                fontSize: 11,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: s['vesselsIsAll'] == true
                                ? const Color(0xFFEFF6FF)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s['vessels'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: s['vesselsIsAll'] == true
                                  ? actionBlue
                                  : textPrimary,
                            ),
                          ),
                        ),
                      ),

                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isOcrAllowed ? badgeGreenBg : badgeAmberBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isOcrAllowed
                                ? 'Allowed (Reason Required)'
                                : 'Disabled - Camera Only',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isOcrAllowed
                                  ? badgeGreenText
                                  : badgeAmberText,
                            ),
                          ),
                        ),
                      ),

                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              s['appVersion'] as String,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Synced ${s['lastSync']}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isActive ? badgeGreenBg : badgeAmberBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isActive ? 'Active' : 'Suspended',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isActive ? badgeGreenText : badgeAmberText,
                            ),
                          ),
                        ),
                      ),

                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: textMuted,
                              ),
                              tooltip: 'Edit Permissions',
                              onPressed: () => _openSurveyorDrawer(surveyor: s),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.vpn_key_outlined,
                                size: 16,
                                color: textMuted,
                              ),
                              tooltip: 'Reset Password',
                              onPressed: () => _showNotification(
                                'Password Reset',
                                'Password reset SMS sent to $name',
                              ),
                            ),
                            Switch(
                              value: isActive,
                              activeThumbColor: badgeGreenText,
                              onChanged: (val) {
                                setState(() {
                                  s['status'] = val ? 'ACTIVE' : 'SUSPENDED';
                                });
                                _showNotification(
                                  'Status',
                                  '$name marked as ${s['status']}',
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
          const Divider(height: 1, color: borderSlate),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Showing ${surveyorsList.length} of ${_surveyors.length} registered surveyors',
                  style: const TextStyle(fontSize: 12, color: textMuted),
                ),
                const Text(
                  'Dual Multi-Factor & Mobile Device Binding Active',
                  style: TextStyle(fontSize: 12, color: textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
