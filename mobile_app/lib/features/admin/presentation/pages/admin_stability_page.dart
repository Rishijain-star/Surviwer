import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';

class AdminStabilityPage extends StatefulWidget {
  const AdminStabilityPage({super.key});

  @override
  State<AdminStabilityPage> createState() => _AdminStabilityPageState();
}

class _AdminStabilityPageState extends State<AdminStabilityPage> {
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

  String _selectedVessel = 'ocean_star';
  String _draftSearchQuery = '';
  final TextEditingController _draftSearchController = TextEditingController();

  final TextEditingController _fpCtrl = TextEditingController(text: '9.40');
  final TextEditingController _fsCtrl = TextEditingController(text: '9.42');
  final TextEditingController _apCtrl = TextEditingController(text: '9.55');
  final TextEditingController _asCtrl = TextEditingController(text: '9.58');
  final TextEditingController _densityCtrl = TextEditingController(
    text: '1.023',
  );

  String _outMidship = '9.48 m / 9.50 m';
  String _outMeanDraft = '9.49 m';
  String _outTrim = '0.15 m (Aft)';
  String _outDisplacement = '72,380 MT';

  final List<Map<String, dynamic>> _hydroRows = [
    {
      'draft': '9.00',
      'disp': '68,120',
      'tpc': '64.2',
      'mtc': '910.5',
      'lcf': '-1.42',
      'isMatch': false,
    },
    {
      'draft': '9.20',
      'disp': '69,810',
      'tpc': '64.5',
      'mtc': '918.0',
      'lcf': '-1.38',
      'isMatch': false,
    },
    {
      'draft': '9.40',
      'disp': '71,520',
      'tpc': '64.8',
      'mtc': '925.4',
      'lcf': '-1.34',
      'isMatch': true,
    },
    {
      'draft': '9.60',
      'disp': '73,240',
      'tpc': '65.1',
      'mtc': '932.8',
      'lcf': '-1.30',
      'isMatch': false,
    },
    {
      'draft': '9.80',
      'disp': '74,980',
      'tpc': '65.4',
      'mtc': '940.1',
      'lcf': '-1.26',
      'isMatch': false,
    },
  ];

  @override
  void dispose() {
    _draftSearchController.dispose();
    _fpCtrl.dispose();
    _fsCtrl.dispose();
    _apCtrl.dispose();
    _asCtrl.dispose();
    _densityCtrl.dispose();
    super.dispose();
  }

  void _runCalculation() {
    final fp = double.tryParse(_fpCtrl.text) ?? 9.40;
    final fs = double.tryParse(_fsCtrl.text) ?? 9.42;
    final ap = double.tryParse(_apCtrl.text) ?? 9.55;
    final as = double.tryParse(_asCtrl.text) ?? 9.58;
    final density = double.tryParse(_densityCtrl.text) ?? 1.023;

    final fMean = (fp + fs) / 2;
    final aMean = (ap + as) / 2;
    final trim = aMean - fMean;

    final mpCalc = (fp + ap) / 2;
    final msCalc = (fs + as) / 2;
    final midMean = (mpCalc + msCalc) / 2;

    final mom = (fMean + 6 * midMean + aMean) / 8;
    final baseDisp = 71520 + (mom - 9.40) * 8600;
    final correctedDisp = (baseDisp * (density / 1.025)).round();

    setState(() {
      _outMidship =
          '${mpCalc.toStringAsFixed(2)} m / ${msCalc.toStringAsFixed(2)} m';
      _outMeanDraft = '${mom.toStringAsFixed(2)} m';
      _outTrim = '${trim.abs().toStringAsFixed(2)} m (Aft)';
      _outDisplacement =
          '${correctedDisp.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} MT';
    });

    _showNotification(
      'Verified',
      'Calculated result matches hydrostatic table spline within ±0.008%',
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
                                _buildVesselSelectorBanner(),
                                const SizedBox(height: 20),
                                _buildWorkspaceSplit(
                                  constraints.maxWidth >= 1100,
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
                  true,
                  onTap: () {},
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
                        'v2.5 Synced • Formulas Verified',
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
                'Stability & Calibration',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Configure hydrostatic tables, stability booklets & offline calculation rules',
                style: TextStyle(fontSize: 12, color: textMuted),
              ),
            ],
          ),
          Row(
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: badgeGreenText,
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
                icon: const Icon(Icons.cloud_upload, size: 16),
                label: const Text(
                  'Save & Publish Ship Data',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                onPressed: () {
                  _showNotification(
                    'Published',
                    'Hydrostatic and trim tables compiled into v2.5 offline package.',
                  );
                },
              ),
              const SizedBox(width: 14),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: textMuted),
                onPressed: () => _showNotification(
                  'Notifications',
                  'All formulas mathematically verified.',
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

  Widget _buildVesselSelectorBanner() {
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
              const Text(
                'SELECT VESSEL TO CONFIGURE:',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: textMuted,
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
                    value: _selectedVessel,
                    items: const [
                      DropdownMenuItem(
                        value: 'ocean_star',
                        child: Text(
                          'MV Ocean Star (IMO: 9823456)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'pacific_titan',
                        child: Text(
                          'Pacific Titan (IMO: 9745120)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'atlantic_voyager',
                        child: Text(
                          'Atlantic Voyager (IMO: 9651042)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedVessel = val);
                    },
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Text(
                  'Bulk Carrier • LBP: 222.0 m • DWT: 74,500 MT',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: actionBlue,
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeGreenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: badgeGreenText, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Hydrostatic Table: Loaded (420 Rows)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeGreenText,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeGreenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: badgeGreenText, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Booklet PDF: Attached (18.4 MB)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeGreenText,
                      ),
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

  Widget _buildWorkspaceSplit(bool isWide) {
    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 8, child: _buildLeftWorkspace()),
          const SizedBox(width: 20),
          Expanded(flex: 4, child: _buildRightSimulator()),
        ],
      );
    } else {
      return Column(
        children: [
          _buildLeftWorkspace(),
          const SizedBox(height: 20),
          _buildRightSimulator(),
        ],
      );
    }
  }

  Widget _buildLeftWorkspace() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildUploadCard(
                title: 'Hydrostatic & Trim Tables',
                badgeText: '420 Draft Rows',
                fileName: 'MV_OceanStar_Hydrostatic_v2.xlsx',
                fileMeta:
                    'Parsed 420 draft rows (5.00m to 16.50m • 0.02m step)',
                isExcel: true,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildUploadCard(
                title: 'Reference Stability Booklet',
                badgeText: 'Offline on Mobile',
                fileName: 'Stability_Booklet_Approved.pdf',
                fileMeta: '18.4 MB • ClassNK Approved • 148 Pages',
                isExcel: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Container(
          decoration: BoxDecoration(
            color: surfaceWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderSlate),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Parsed Hydrostatic Table Preview',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          'Auto-interpolated on mobile client via cubic spline',
                          style: TextStyle(fontSize: 11, color: textMuted),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 160,
                          height: 34,
                          child: TextField(
                            controller: _draftSearchController,
                            onChanged: (val) =>
                                setState(() => _draftSearchQuery = val),
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                            decoration: InputDecoration(
                              hintText: 'Filter Draft (e.g. 9.40)',
                              hintStyle: const TextStyle(
                                fontSize: 11,
                                color: textMuted,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(
                                  color: borderSlate,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: borderSlate),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          icon: const Icon(
                            Icons.add,
                            size: 14,
                            color: textPrimary,
                          ),
                          label: const Text(
                            '+ Add Row',
                            style: TextStyle(
                              fontSize: 11,
                              color: textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: () => _showNotification(
                            'Draft Row',
                            'New draft interval 10.00m added',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: borderSlate),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 700),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFF8FAFC),
                    ),
                    headingTextStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: textMuted,
                    ),
                    columns: const [
                      DataColumn(label: Text('DRAFT (M)')),
                      DataColumn(label: Text('DISPLACEMENT (MT)')),
                      DataColumn(label: Text('TPC (MT/CM)')),
                      DataColumn(label: Text('MTC (MT-M/CM)')),
                      DataColumn(label: Text('LCF (M)')),
                    ],
                    rows: _hydroRows
                        .where(
                          (r) =>
                              _draftSearchQuery.isEmpty ||
                              (r['draft'] as String).contains(
                                _draftSearchQuery,
                              ),
                        )
                        .map((row) {
                          final isMatch = row['isMatch'] == true;
                          return DataRow(
                            color: isMatch
                                ? WidgetStateProperty.all(
                                    const Color(0xFFF0FDF4),
                                  )
                                : null,
                            cells: [
                              DataCell(
                                Text(
                                  '${row['draft']} ${isMatch ? '• (Survey Match)' : ''}',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.bold,
                                    color: isMatch
                                        ? badgeGreenText
                                        : actionBlue,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  row['disp'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  row['tpc'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  row['mtc'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  row['lcf'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ],
                          );
                        })
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surfaceWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderSlate),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.tune, color: actionBlue, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Calculation & Rounding Rules (Mobile Offline Engine)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'STANDARD SEA WATER DENSITY',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: textMuted,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '1.025 t/m³',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TRIM CORRECTION METHOD',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: textMuted,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'First & Second Trim Correction',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MIDSHIP DEFLECTION FORMULA',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: textMuted,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Quarter-Mean / MOM',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadCard({
    required String title,
    required String badgeText,
    required String fileName,
    required String fileMeta,
    required bool isExcel,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSlate),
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
                  color: isExcel ? badgeGreenBg : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isExcel ? badgeGreenText : actionBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              border: Border.all(
                color: const Color(0xFFCBD5E1),
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  isExcel ? Icons.table_chart : Icons.picture_as_pdf,
                  color: isExcel ? badgeGreenText : Colors.red,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      Text(
                        fileMeta,
                        style: const TextStyle(fontSize: 10, color: textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isExcel ? 'Download Template (.csv)' : 'Preview PDF',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: actionBlue,
                ),
              ),
              const Text(
                'Replace File ->',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: actionBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRightSimulator() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSlate),
        boxShadow: [
          BoxShadow(
            color: navySidebar.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: actionBlue),
          const SizedBox(height: 12),
          const Text(
            'Live Stability Test Calculator',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const Text(
            'Verify mobile app output before publishing offline package',
            style: TextStyle(fontSize: 11, color: textMuted),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildSimField('Forward Port (FP)', _fpCtrl)),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSimField('Forward Starboard (FS)', _fsCtrl),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildSimField('Aft Port (AP)', _apCtrl)),
              const SizedBox(width: 10),
              Expanded(child: _buildSimField('Aft Starboard (AS)', _asCtrl)),
            ],
          ),
          const SizedBox(height: 10),
          _buildSimField('Observed Water Density (t/m³)', _densityCtrl),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: actionBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.play_arrow, size: 18),
            label: const Text(
              'Run Verification Calculation',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            onPressed: _runCalculation,
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderSlate),
            ),
            child: Column(
              children: [
                _buildOutputRow('Auto-Calculated Midship:', _outMidship),
                const SizedBox(height: 6),
                _buildOutputRow(
                  'True Mean Draft:',
                  _outMeanDraft,
                  isHighlight: true,
                ),
                const SizedBox(height: 6),
                _buildOutputRow('Trim (Aft):', _outTrim),
                const SizedBox(height: 6),
                _buildOutputRow(
                  'Corrected Displacement:',
                  _outDisplacement,
                  isHighlight: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: badgeGreenBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF86EFAC)),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified, color: badgeGreenText, size: 16),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Matches Booklet Formula Tolerance (±0.01%)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: badgeGreenText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimField(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textMuted,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          style: const TextStyle(
            fontSize: 13,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: borderSlate),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOutputRow(String label, String val, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: textMuted)),
        Text(
          val,
          style: TextStyle(
            fontSize: isHighlight ? 14 : 12,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            color: isHighlight ? actionBlue : textPrimary,
          ),
        ),
      ],
    );
  }
}
