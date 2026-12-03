import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';

class AdminFleetPage extends StatefulWidget {
  const AdminFleetPage({super.key});

  @override
  State<AdminFleetPage> createState() => _AdminFleetPageState();
}

class _AdminFleetPageState extends State<AdminFleetPage> {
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
  String _selectedTypeFilter = 'ALL';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _vessels = [
    {
      'id': 1,
      'name': 'MV Ocean Star',
      'imo': '9823456',
      'callSign': '3E2198',
      'type': 'Bulk Carrier',
      'flag': 'Panama',
      'loa': 229.0,
      'lbp': 220.5,
      'breadth': 32.2,
      'depth': 20.5,
      'draft': 14.45,
      'dwt': '74,500 MT',
      'dwtNum': 74500,
      'lightship': 12100,
      'status': 'CONFIGURED',
      'updated': '14 Nov 2026',
      'fp': 1.25,
      'mp': 0.00,
      'ap': 2.40,
    },
    {
      'id': 2,
      'name': 'Pacific Titan',
      'imo': '9745120',
      'callSign': 'V7AC9',
      'type': 'Bulk Carrier',
      'flag': 'Liberia',
      'loa': 292.0,
      'lbp': 282.0,
      'breadth': 45.0,
      'depth': 24.8,
      'draft': 18.10,
      'dwt': '115,000 MT',
      'dwtNum': 115000,
      'lightship': 21500,
      'status': 'CONFIGURED',
      'updated': '14 Nov 2026',
      'fp': 1.80,
      'mp': 0.00,
      'ap': 3.10,
    },
    {
      'id': 3,
      'name': 'Nordic Pioneer',
      'imo': '9882314',
      'callSign': 'V7HL2',
      'type': 'Container',
      'flag': 'Marshall Is.',
      'loa': 199.9,
      'lbp': 188.0,
      'breadth': 30.0,
      'depth': 16.8,
      'draft': 11.50,
      'dwt': '38,200 MT',
      'dwtNum': 38200,
      'lightship': 9800,
      'status': 'PENDING',
      'updated': '13 Nov 2026',
      'fp': 0.90,
      'mp': 0.00,
      'ap': 1.75,
    },
    {
      'id': 4,
      'name': 'Atlantic Voyager',
      'imo': '9651042',
      'callSign': '9V8214',
      'type': 'Tanker',
      'flag': 'Singapore',
      'loa': 245.0,
      'lbp': 235.0,
      'breadth': 42.0,
      'depth': 21.2,
      'draft': 15.20,
      'dwt': '105,400 MT',
      'dwtNum': 105400,
      'lightship': 18900,
      'status': 'CONFIGURED',
      'updated': '13 Nov 2026',
      'fp': 1.40,
      'mp': 0.00,
      'ap': 2.80,
    },
    {
      'id': 5,
      'name': 'Baltic Explorer',
      'imo': '9912048',
      'callSign': '9HA4821',
      'type': 'General Cargo',
      'flag': 'Malta',
      'loa': 180.5,
      'lbp': 171.0,
      'breadth': 28.0,
      'depth': 15.2,
      'draft': 10.20,
      'dwt': '32,500 MT',
      'dwtNum': 32500,
      'lightship': 7600,
      'status': 'PENDING',
      'updated': '12 Nov 2026',
      'fp': 1.10,
      'mp': 0.00,
      'ap': 1.95,
    },
    {
      'id': 6,
      'name': 'Sea Horizon',
      'imo': '9632881',
      'callSign': '5B4190',
      'type': 'Bulk Carrier',
      'flag': 'Cyprus',
      'loa': 225.0,
      'lbp': 216.0,
      'breadth': 32.2,
      'depth': 19.8,
      'draft': 14.10,
      'dwt': '68,900 MT',
      'dwtNum': 68900,
      'lightship': 11800,
      'status': 'CONFIGURED',
      'updated': '12 Nov 2026',
      'fp': 1.30,
      'mp': 0.00,
      'ap': 2.50,
    },
    {
      'id': 7,
      'name': 'Golden Mercury',
      'imo': '9831902',
      'callSign': 'VRKJ8',
      'type': 'Container',
      'flag': 'Hong Kong',
      'loa': 260.0,
      'lbp': 248.0,
      'breadth': 37.5,
      'depth': 19.5,
      'draft': 12.80,
      'dwt': '54,000 MT',
      'dwtNum': 54000,
      'lightship': 14200,
      'status': 'CONFIGURED',
      'updated': '11 Nov 2026',
      'fp': 1.50,
      'mp': 0.00,
      'ap': 2.90,
    },
    {
      'id': 8,
      'name': 'Oriental Jade',
      'imo': '9710344',
      'callSign': 'C6DJ3',
      'type': 'Tanker',
      'flag': 'Bahamas',
      'loa': 274.0,
      'lbp': 262.0,
      'breadth': 48.0,
      'depth': 23.0,
      'draft': 16.50,
      'dwt': '150,000 MT',
      'dwtNum': 150000,
      'lightship': 24500,
      'status': 'CONFIGURED',
      'updated': '10 Nov 2026',
      'fp': 2.10,
      'mp': 0.00,
      'ap': 3.40,
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredVessels {
    return _vessels.where((ship) {
      if (_selectedStatusFilter == 'CONFIGURED' &&
          ship['status'] != 'CONFIGURED') {
        return false;
      }
      if (_selectedStatusFilter == 'PENDING' && ship['status'] != 'PENDING') {
        return false;
      }
      if (_selectedTypeFilter != 'ALL' && ship['type'] != _selectedTypeFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchName = ship['name'].toString().toLowerCase().contains(query);
        final matchImo = ship['imo'].toString().toLowerCase().contains(query);
        final matchFlag = ship['flag'].toString().toLowerCase().contains(query);
        final matchType = ship['type'].toString().toLowerCase().contains(query);
        if (!matchName && !matchImo && !matchFlag && !matchType) {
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

  void _openShipDrawer({Map<String, dynamic>? vessel}) {
    final isEditing = vessel != null;
    final nameCtrl = TextEditingController(text: vessel?['name'] ?? '');
    final imoCtrl = TextEditingController(text: vessel?['imo'] ?? '');
    final callSignCtrl = TextEditingController(text: vessel?['callSign'] ?? '');
    final flagCtrl = TextEditingController(text: vessel?['flag'] ?? 'Panama');
    String vesselType = vessel?['type'] ?? 'Bulk Carrier';

    final loaCtrl = TextEditingController(
      text: (vessel?['loa'] ?? 229.0).toString(),
    );
    final lbpCtrl = TextEditingController(
      text: (vessel?['lbp'] ?? 220.5).toString(),
    );
    final breadthCtrl = TextEditingController(
      text: (vessel?['breadth'] ?? 32.2).toString(),
    );
    final depthCtrl = TextEditingController(
      text: (vessel?['depth'] ?? 20.5).toString(),
    );
    final draftCtrl = TextEditingController(
      text: (vessel?['draft'] ?? 14.45).toString(),
    );
    final dwtCtrl = TextEditingController(
      text: (vessel?['dwtNum'] ?? 74500).toString(),
    );
    final lightshipCtrl = TextEditingController(
      text: (vessel?['lightship'] ?? 12100).toString(),
    );

    final fpCtrl = TextEditingController(
      text: (vessel?['fp'] ?? 1.25).toString(),
    );
    final mpCtrl = TextEditingController(
      text: (vessel?['mp'] ?? 0.00).toString(),
    );
    final apCtrl = TextEditingController(
      text: (vessel?['ap'] ?? 2.40).toString(),
    );

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: navySidebar.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, anim1, anim2) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: surfaceWhite,
            child: SizedBox(
              width: 560,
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
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.directions_boat,
                                      color: actionBlue,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isEditing
                                          ? 'Edit Particulars: ${vessel['name']}'
                                          : 'Add / Edit Ship',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: textMuted,
                                  ),
                                  onPressed: () => Navigator.pop(ctx),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFF93C5FD),
                                      ),
                                    ),
                                    child: const Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 10,
                                          backgroundColor: actionBlue,
                                          child: Text(
                                            '1',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '1. Particulars & Marks',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: actionBlue,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: borderSlate),
                                    ),
                                    child: const Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 10,
                                          backgroundColor: Color(0xFF94A3B8),
                                          child: Text(
                                            '2',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '2. Stability & Calibration',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: textMuted,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFormSection(
                                title: 'Section A • Basic Vessel Details',
                                badge: 'Required',
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInput(
                                          'Ship Name *',
                                          nameCtrl,
                                          hint: 'e.g. MV Ocean Star',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildInput(
                                          'IMO Number (7 Digits) *',
                                          imoCtrl,
                                          hint: 'e.g. 9823456',
                                          isMono: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInput(
                                          'Call Sign',
                                          callSignCtrl,
                                          hint: 'e.g. 3E2198',
                                          isMono: true,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildInput(
                                          'Flag State *',
                                          flagCtrl,
                                          hint: 'e.g. Panama',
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
                                        'Vessel Type *',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: borderSlate,
                                          ),
                                          color: surfaceWhite,
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: vesselType,
                                            isExpanded: true,
                                            items:
                                                [
                                                  'Bulk Carrier',
                                                  'Container',
                                                  'Tanker',
                                                  'General Cargo',
                                                ].map((t) {
                                                  return DropdownMenuItem(
                                                    value: t,
                                                    child: Text(
                                                      t,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                            onChanged: (val) {
                                              if (val != null) {
                                                setDrawerState(
                                                  () => vesselType = val,
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),

                                  InkWell(
                                    onTap: () => _showNotification(
                                      'Upload',
                                      'Profile photo uploaded successfully.',
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        border: Border.all(
                                          color: const Color(0xFFCBD5E1),
                                          style: BorderStyle.solid,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Column(
                                        children: [
                                          Icon(
                                            Icons.cloud_upload_outlined,
                                            color: actionBlue,
                                            size: 28,
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            'Click to upload vessel profile photo or drag & drop',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: actionBlue,
                                            ),
                                          ),
                                          Text(
                                            'PNG, JPG up to 10MB (recommended 800x500px)',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              _buildFormSection(
                                title:
                                    'Section B • Hull Dimensions (Principal)',
                                badge: 'Moulded',
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInput(
                                          'LOA',
                                          loaCtrl,
                                          suffix: 'm',
                                          isMono: true,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildInput(
                                          'LBP',
                                          lbpCtrl,
                                          suffix: 'm',
                                          isMono: true,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildInput(
                                          'Breadth',
                                          breadthCtrl,
                                          suffix: 'm',
                                          isMono: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInput(
                                          'Depth (D)',
                                          depthCtrl,
                                          suffix: 'm',
                                          isMono: true,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildInput(
                                          'Summer Draft',
                                          draftCtrl,
                                          suffix: 'm',
                                          isMono: true,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildInput(
                                          'DWT',
                                          dwtCtrl,
                                          suffix: 'MT',
                                          isMono: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  _buildInput(
                                    'Lightship Weight',
                                    lightshipCtrl,
                                    suffix: 'MT',
                                    isMono: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              _buildFormSection(
                                title:
                                    'Section C • Draft Mark Longitudinal Positions',
                                badge: 'Trim Baseline',
                                children: [
                                  const Text(
                                    'Distances from perpendiculars for high-precision trim & deflection corrections.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Table(
                                    border: TableBorder.all(
                                      color: borderSlate,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    children: [
                                      const TableRow(
                                        decoration: BoxDecoration(
                                          color: Color(0xFFF8FAFC),
                                        ),
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Mark Location',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: textMuted,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Ref Perpendicular',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: textMuted,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Distance (m)',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: textMuted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      TableRow(
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Forward Marks (FP/FS)',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Fore Perp (FP)',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: textMuted,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: _buildTableInput(fpCtrl),
                                          ),
                                        ],
                                      ),
                                      TableRow(
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Midship Marks (MP/MS)',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Midship Section (⊗)',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: textMuted,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: _buildTableInput(mpCtrl),
                                          ),
                                        ],
                                      ),
                                      TableRow(
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Aft Marks (AP/AS)',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text(
                                              'Aft Perp (AP)',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: textMuted,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: _buildTableInput(apCtrl),
                                          ),
                                        ],
                                      ),
                                    ],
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
                              icon: const Icon(Icons.arrow_forward, size: 16),
                              label: const Text(
                                'Save & Next: Stability Config ->',
                              ),
                              onPressed: () {
                                if (nameCtrl.text.isEmpty ||
                                    imoCtrl.text.isEmpty) {
                                  _showNotification(
                                    'Validation',
                                    'Please enter Ship Name and IMO Number',
                                    isSuccess: false,
                                  );
                                  return;
                                }
                                setState(() {
                                  if (isEditing) {
                                    vessel['name'] = nameCtrl.text;
                                    vessel['imo'] = imoCtrl.text;
                                    vessel['type'] = vesselType;
                                    vessel['flag'] = flagCtrl.text;
                                  } else {
                                    _vessels.insert(0, {
                                      'id':
                                          DateTime.now().millisecondsSinceEpoch,
                                      'name': nameCtrl.text,
                                      'imo': imoCtrl.text,
                                      'callSign': callSignCtrl.text,
                                      'type': vesselType,
                                      'flag': flagCtrl.text,
                                      'loa':
                                          double.tryParse(loaCtrl.text) ??
                                          229.0,
                                      'lbp':
                                          double.tryParse(lbpCtrl.text) ??
                                          220.5,
                                      'breadth':
                                          double.tryParse(breadthCtrl.text) ??
                                          32.2,
                                      'depth':
                                          double.tryParse(depthCtrl.text) ??
                                          20.5,
                                      'draft':
                                          double.tryParse(draftCtrl.text) ??
                                          14.45,
                                      'dwt': '${dwtCtrl.text} MT',
                                      'dwtNum':
                                          int.tryParse(dwtCtrl.text) ?? 74500,
                                      'lightship':
                                          int.tryParse(lightshipCtrl.text) ??
                                          12100,
                                      'status': 'PENDING',
                                      'updated': 'Today',
                                      'fp':
                                          double.tryParse(fpCtrl.text) ?? 1.25,
                                      'mp': double.tryParse(mpCtrl.text) ?? 0.0,
                                      'ap':
                                          double.tryParse(apCtrl.text) ?? 2.40,
                                    });
                                  }
                                });
                                Navigator.pop(ctx);
                                _showNotification(
                                  'Saved',
                                  '${nameCtrl.text} saved! Navigating to Screen 3: Stability Config',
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

  Widget _buildFormSection({
    required String title,
    required String badge,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceWhite,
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

  Widget _buildInput(
    String label,
    TextEditingController ctrl, {
    String? hint,
    String? suffix,
    bool isMono = false,
  }) {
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
          style: TextStyle(
            fontSize: 13,
            color: textPrimary,
            fontFamily: isMono ? 'monospace' : null,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: textMuted),
            suffixText: suffix,
            suffixStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: textMuted,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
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
      ],
    );
  }

  Widget _buildTableInput(TextEditingController ctrl) {
    return SizedBox(
      height: 32,
      child: TextField(
        controller: ctrl,
        textAlign: TextAlign.right,
        style: const TextStyle(
          fontSize: 12,
          fontFamily: 'monospace',
          fontWeight: FontWeight.bold,
        ),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: borderSlate),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: borderSlate),
          ),
        ),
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
                                _buildVesselsTableCard(),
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
                  true,
                  onTap: () {},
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
                        'v2.5 Synced • 24 Ships Ready',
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
                'Fleet / Ships Management',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Manage registered vessels, hull particulars & draft mark positions',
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
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  '+ Add New Ship',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                onPressed: () => _openShipDrawer(),
              ),
              const SizedBox(width: 14),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: textMuted),
                onPressed: () => _showNotification(
                  'Notifications',
                  'All 24 fleet configs synced',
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
                  onChanged: (val) {
                    setState(() => _searchQuery = val);
                  },
                  style: const TextStyle(fontSize: 13, color: textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search by Ship Name, IMO Number, or Flag...',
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
                    enabledBorder: OutlineInputBorder(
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
                    value: _selectedTypeFilter,
                    items: const [
                      DropdownMenuItem(
                        value: 'ALL',
                        child: Text(
                          'All Types',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Bulk Carrier',
                        child: Text(
                          'Bulk Carrier',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Container',
                        child: Text(
                          'Container',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Tanker',
                        child: Text(
                          'Tanker / Oil',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'General Cargo',
                        child: Text(
                          'General Cargo',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedTypeFilter = val);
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
              _buildFilterPill('All Ships (24)', 'ALL'),
              _buildFilterPill('Stability Configured (22)', 'CONFIGURED'),
              _buildFilterPill('Pending Config (2)', 'PENDING'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, String statusKey) {
    final isSelected = _selectedStatusFilter == statusKey;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        setState(() => _selectedStatusFilter = statusKey);
      },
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

  Widget _buildVesselsTableCard() {
    final ships = _filteredVessels;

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
              constraints: const BoxConstraints(minWidth: 1160),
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
                horizontalMargin: 20,
                columnSpacing: 24,
                columns: const [
                  DataColumn(label: Text('VESSEL NAME & IMO')),
                  DataColumn(label: Text('TYPE & FLAG')),
                  DataColumn(label: Text('PRINCIPAL DIMENSIONS')),
                  DataColumn(label: Text('DEADWEIGHT (DWT)')),
                  DataColumn(label: Text('STABILITY BOOKLET')),
                  DataColumn(label: Text('LAST UPDATED')),
                  DataColumn(label: Text('ACTIONS')),
                ],
                rows: ships.map((ship) {
                  final isConfigured = ship['status'] == 'CONFIGURED';
                  return DataRow(
                    cells: [
                      DataCell(
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [navySidebar, Color(0xFF20476E)],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.directions_boat,
                                color: Color(0xFF93C5FD),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  ship['name'] as String,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'IMO: ${ship['imo']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'monospace',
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
                              ship['type'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              '• ${ship['flag']}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: textMuted,
                              ),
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
                              'LOA: ${(ship['loa'] as double).toStringAsFixed(1)} m | B: ${(ship['breadth'] as double).toStringAsFixed(1)} m | D: ${(ship['depth'] as double).toStringAsFixed(1)} m',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'LBP: ${(ship['lbp'] as double).toStringAsFixed(1)} m • Summer: ${(ship['draft'] as double).toStringAsFixed(2)} m',
                              style: const TextStyle(
                                fontSize: 11,
                                color: textMuted,
                              ),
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
                              ship['dwt'] as String,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Light: ${(ship['lightship'] as int)} MT',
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
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isConfigured ? badgeGreenBg : badgeAmberBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isConfigured
                                    ? Icons.check_circle
                                    : Icons.warning_amber,
                                size: 14,
                                color: isConfigured
                                    ? badgeGreenText
                                    : badgeAmberText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isConfigured
                                    ? 'Configured & Active'
                                    : 'Booklet Missing',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isConfigured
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
                          ship['updated'] as String,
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
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFFEFF6FF),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                              ),
                              icon: const Icon(
                                Icons.tune,
                                size: 13,
                                color: actionBlue,
                              ),
                              label: const Text(
                                'Stability',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: actionBlue,
                                ),
                              ),
                              onPressed: () {
                                _showNotification(
                                  'Screen 3',
                                  'Stability & Calibration for ${ship['name']}',
                                );
                              },
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: textMuted,
                              ),
                              tooltip: 'Edit Particulars',
                              onPressed: () => _openShipDrawer(vessel: ship),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 16,
                                color: textMuted,
                              ),
                              tooltip: 'Archive Vessel',
                              onPressed: () {
                                setState(() {
                                  _vessels.removeWhere(
                                    (s) => s['id'] == ship['id'],
                                  );
                                });
                                _showNotification(
                                  'Archived',
                                  '${ship['name']} removed from active fleet',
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
          if (ships.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'No matching vessels found in fleet repository.',
                  style: TextStyle(color: textMuted, fontSize: 14),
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
                  'Showing ${ships.length} of ${_vessels.length} registered fleet vessels',
                  style: const TextStyle(fontSize: 12, color: textMuted),
                ),
                const Text(
                  'Dual Cryptographic Verification Active',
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
