import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';

class DetectedReadingPage extends StatefulWidget {
  const DetectedReadingPage({
    super.key,
    this.initialReading = '9.40',
    this.confidence = 96,
    this.stationName = 'Forward - Port (FP)',
  });

  final String initialReading;
  final int confidence;
  final String stationName;

  @override
  State<DetectedReadingPage> createState() => _DetectedReadingPageState();
}

class _DetectedReadingPageState extends State<DetectedReadingPage> {
  late final TextEditingController _readingController;

  static const _sampleThumbnails = [
    _ThumbnailData(
      marks: ['04', '02', '9M', '08'],
      waterlineIndex: 2,
    ),
    _ThumbnailData(
      marks: ['06', '04', '9M', '08'],
      waterlineIndex: 2,
    ),
    _ThumbnailData(
      marks: ['08', '06', '9M', '02'],
      waterlineIndex: 2,
    ),
    _ThumbnailData(
      marks: ['06', '04', '9M', '08'],
      waterlineIndex: 2,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _readingController = TextEditingController(text: widget.initialReading);
  }

  @override
  void dispose() {
    _readingController.dispose();
    super.dispose();
  }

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
          'Detected Reading',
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
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 40,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          SizedBox(
                            height: 72,
                            child: Row(
                              children: List.generate(
                                _sampleThumbnails.length,
                                (index) => Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: index == _sampleThumbnails.length - 1
                                          ? 0
                                          : 8,
                                    ),
                                    child: _DraftMarkThumbnail(
                                      data: _sampleThumbnails[index],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 20,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FAF4),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFBBE8D0),
                                width: 1.2,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Final Reading (Suggested)',
                                  style: TextStyle(
                                    color: Color(0xFF0F5A38),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      _readingController.text.isNotEmpty
                                          ? _readingController.text
                                          : widget.initialReading,
                                      style: const TextStyle(
                                        color: Color(0xFF08A65A),
                                        fontSize: 34,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'm',
                                      style: TextStyle(
                                        color: Color(0xFF08A65A),
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                RichText(
                                  text: TextSpan(
                                    text: 'Confidence: ',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '${widget.confidence}%',
                                        style: const TextStyle(
                                          color: Color(0xFF1677C8),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          const Text(
                            'Edit Reading (If needed)',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 52,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _readingController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      filled: false,
                                      fillColor: Colors.transparent,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    onChanged: (_) {
                                      setState(() {});
                                    },
                                  ),
                                ),
                                const Text(
                                  'meters',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.only(top: 32, bottom: 8),
                        child: Row(
                          children: [

                            Expanded(
                              child: SizedBox(
                                height: 52,
                                child: OutlinedButton(
                                  onPressed: () => Navigator.of(context).pop(),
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
                                  child: const Text(
                                    'Retake',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            Expanded(
                              child: SizedBox(
                                height: 52,
                                child: FilledButton(
                                  onPressed: () {
                                    context.pushNamed(
                                      RouteNames.draftReadingsSummary,
                                    );
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        AppColors.referenceActionBlue,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 2,
                                  ),
                                  child: const Text(
                                    'Confirm',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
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

class _ThumbnailData {
  const _ThumbnailData({
    required this.marks,
    required this.waterlineIndex,
  });

  final List<String> marks;
  final int waterlineIndex;
}

class _DraftMarkThumbnail extends StatelessWidget {
  const _DraftMarkThumbnail({required this.data});

  final _ThumbnailData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E2D40), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B2D4F),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          fit: StackFit.expand,
          children: [

            Column(
              children: [

                Expanded(
                  flex: 3,
                  child: Container(color: const Color(0xFF1B2A38)),
                ),

                Expanded(
                  flex: 4,
                  child: Container(color: const Color(0xFF751E1E)),
                ),

                Expanded(
                  flex: 3,
                  child: Container(color: const Color(0xFF0F4359)),
                ),
              ],
            ),

            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: data.marks
                      .map(
                        (mark) => Text(
                          mark,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                            letterSpacing: 0.5,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),

            Positioned(
              right: 4,
              bottom: 4,
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Color(0xFF08A65A),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

