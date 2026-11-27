import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';

class CaptureDraftsPage extends StatefulWidget {
  const CaptureDraftsPage({super.key});

  @override
  State<CaptureDraftsPage> createState() => _CaptureDraftsPageState();
}

class _CaptureDraftsPageState extends State<CaptureDraftsPage> {
  int _activeStationIndex = 0;

  static const _stations = [
    _DraftStation(
      stepText: '1 OF 4',
      title: 'Forward - Port (FP)',
      code: 'FP',
      pinFraction: 0.18,
    ),
    _DraftStation(
      stepText: '2 OF 4',
      title: 'Mid - Port (MP)',
      code: 'MP',
      pinFraction: 0.50,
    ),
    _DraftStation(
      stepText: '3 OF 4',
      title: 'Aft - Port (AP)',
      code: 'AP',
      pinFraction: 0.82,
    ),
    _DraftStation(
      stepText: '4 OF 4',
      title: 'Forward - Starboard (FS)',
      code: 'FS',
      pinFraction: 0.18,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentStation = _stations[_activeStationIndex];

    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'Capture Drafts',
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
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      Column(
                        children: [
                          const SizedBox(height: 8),

                          Text(
                            currentStation.stepText,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 6),

                          Text(
                            currentStation.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 32),

                          _ShipDraftIllustration(
                            activeStationIndex: _activeStationIndex,
                            onSelectStation: (index) {
                              setState(() => _activeStationIndex = index);
                            },
                          ),
                        ],
                      ),

                      Column(
                        children: [
                          const SizedBox(height: 24),
                          const Text(
                            'Capture 3–4 photos or record a short video\nfor accurate reading.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Keep the draft markings visible and in focus.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 24),

                          SizedBox(
                            height: 52,
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                context.pushNamed(
                                  RouteNames.detectedReading,
                                  extra: {
                                    'reading': '9.40',
                                    'confidence': 96,
                                    'station': currentStation.title,
                                  },
                                );
                              },
                              icon: const Icon(
                                Icons.camera_alt_outlined,
                                size: 22,
                              ),
                              label: const Text(
                                'Capture Photos',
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
                            child: OutlinedButton.icon(
                              onPressed: () {
                                context.pushNamed(
                                  RouteNames.detectedReading,
                                  extra: {
                                    'reading': '9.40',
                                    'confidence': 96,
                                    'station': currentStation.title,
                                  },
                                );
                              },
                              icon: const Icon(
                                Icons.videocam_outlined,
                                size: 24,
                              ),
                              label: const Text(
                                'Record Video',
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
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DraftStation {
  const _DraftStation({
    required this.stepText,
    required this.title,
    required this.code,
    required this.pinFraction,
  });

  final String stepText;
  final String title;
  final String code;
  final double pinFraction;
}

class _ShipDraftIllustration extends StatelessWidget {
  const _ShipDraftIllustration({
    required this.activeStationIndex,
    required this.onSelectStation,
  });

  final int activeStationIndex;
  final ValueChanged<int> onSelectStation;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        const totalHeight = 180.0;

        final fpX = totalWidth * 0.18;
        final mpX = totalWidth * 0.50;
        final apX = totalWidth * 0.82;

        return SizedBox(
          width: totalWidth,
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [

              CustomPaint(
                size: Size(totalWidth, totalHeight),
                painter: _ShipPainter(
                  fpX: fpX,
                  mpX: mpX,
                  apX: apX,
                ),
              ),

              Positioned(
                left: fpX - 22,
                top: 130,
                child: _StationPinBadge(
                  label: 'FP',
                  isSelected: activeStationIndex == 0 || activeStationIndex == 3,
                  onTap: () => onSelectStation(0),
                ),
              ),

              Positioned(
                left: mpX - 22,
                top: 130,
                child: _StationPinBadge(
                  label: 'MP',
                  isSelected: activeStationIndex == 1,
                  onTap: () => onSelectStation(1),
                ),
              ),

              Positioned(
                left: apX - 22,
                top: 130,
                child: _StationPinBadge(
                  label: 'AP',
                  isSelected: activeStationIndex == 2,
                  onTap: () => onSelectStation(2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StationPinBadge extends StatelessWidget {
  const _StationPinBadge({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: isSelected
              ? Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF08A65A),
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x3308A65A),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}

class _ShipPainter extends CustomPainter {
  const _ShipPainter({
    required this.fpX,
    required this.mpX,
    required this.apX,
  });

  final double fpX;
  final double mpX;
  final double apX;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    const waterlineY = 96.0;

    final waterlinePaint = Paint()
      ..color = const Color(0xFFE2F0FD)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(width * 0.04, waterlineY),
      Offset(width * 0.96, waterlineY),
      waterlinePaint,
    );

    final shipLeft = width * 0.08;
    final shipRight = width * 0.90;
    const deckY = 72.0;

    final redKeelPaint = Paint()
      ..color = const Color(0xFFC92A2A)
      ..style = PaintingStyle.fill;

    final redPath = Path();
    redPath.moveTo(shipLeft + 6, waterlineY - 2);
    redPath.quadraticBezierTo(
      shipLeft + 2,
      waterlineY + 3,
      shipLeft + 22,
      waterlineY + 3,
    );
    redPath.lineTo(shipRight - 36, waterlineY + 3);
    redPath.quadraticBezierTo(
      shipRight - 8,
      waterlineY + 2,
      shipRight - 2,
      waterlineY - 2,
    );
    redPath.close();
    canvas.drawPath(redPath, redKeelPaint);

    final hullPaint = Paint()
      ..color = const Color(0xFF133659)
      ..style = PaintingStyle.fill;

    final hullPath = Path();

    hullPath.moveTo(shipLeft, deckY);
    hullPath.quadraticBezierTo(
      shipLeft - 2,
      waterlineY - 8,
      shipLeft + 6,
      waterlineY,
    );
    hullPath.lineTo(shipRight - 16, waterlineY);

    hullPath.quadraticBezierTo(
      shipRight - 4,
      waterlineY - 6,
      shipRight,
      deckY,
    );
    hullPath.lineTo(shipLeft, deckY);
    hullPath.close();
    canvas.drawPath(hullPath, hullPaint);

    final bridgePaint = Paint()
      ..color = const Color(0xFFF0F4F8)
      ..style = PaintingStyle.fill;

    final bridgeOutlinePaint = Paint()
      ..color = const Color(0xFF133659)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final bridgeRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(shipLeft + 28, deckY - 18, 42, 18),
      topLeft: const Radius.circular(2),
      topRight: const Radius.circular(2),
    );
    canvas.drawRRect(bridgeRect, bridgePaint);
    canvas.drawRRect(bridgeRect, bridgeOutlinePaint);

    final windowPaint = Paint()
      ..color = const Color(0xFF133659)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 5; i++) {
      final wx = shipLeft + 33 + (i * 7.0);
      canvas.drawRect(Rect.fromLTWH(wx, deckY - 12, 4, 3), windowPaint);
    }

    final mastPaint = Paint()
      ..color = const Color(0xFF133659)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final mastX = shipLeft + 49;
    canvas.drawLine(Offset(mastX, deckY - 18), Offset(mastX, deckY - 30), mastPaint);
    canvas.drawLine(Offset(mastX - 4, deckY - 26), Offset(mastX + 4, deckY - 26), mastPaint);

    final hatchPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.fill;

    final hatchOutline = Paint()
      ..color = const Color(0xFF133659)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final h1 = Rect.fromLTWH(shipLeft + 82, deckY - 5, 40, 5);
    final h2 = Rect.fromLTWH(shipLeft + 128, deckY - 5, 40, 5);
    canvas.drawRect(h1, hatchPaint);
    canvas.drawRect(h1, hatchOutline);
    canvas.drawRect(h2, hatchPaint);
    canvas.drawRect(h2, hatchOutline);

    final fwdPoleX = shipRight - 36;
    canvas.drawLine(Offset(fwdPoleX, deckY), Offset(fwdPoleX, deckY - 22), mastPaint);

    final pinLinePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final pinDotPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.fill;

    final stationsX = [fpX, mpX, apX];
    for (final sx in stationsX) {

      canvas.drawCircle(Offset(sx, waterlineY + 8), 3.0, pinDotPaint);

      canvas.drawLine(
        Offset(sx, waterlineY + 12),
        Offset(sx, waterlineY + 28),
        pinLinePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ShipPainter oldDelegate) {
    return oldDelegate.fpX != fpX ||
        oldDelegate.mpX != mpX ||
        oldDelegate.apX != apX;
  }
}

