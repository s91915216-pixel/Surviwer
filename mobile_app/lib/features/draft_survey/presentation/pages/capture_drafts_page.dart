import 'package:surviwer/core/widgets/async_action_button.dart';
import '../../domain/services/draft_stability.dart';
import '../../../../app/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class CaptureDraftsPage extends ConsumerStatefulWidget {
  const CaptureDraftsPage({super.key});

  @override
  ConsumerState<CaptureDraftsPage> createState() => _CaptureDraftsPageState();
}

class _CaptureDraftsPageState extends ConsumerState<CaptureDraftsPage> {
  int _activeStationIndex = 0;
  bool _isProcessingOcr = false;
  final ImagePicker _picker = ImagePicker();
  final Map<String, DraftStability> _windows = {};

  @override
  void initState() {
    super.initState();
    final readings = ref.read(activeSurveyProvider).readings;
    final missing = _stations.indexWhere(
      (station) => !readings.containsKey(station.code),
    );
    _activeStationIndex = missing < 0 ? 0 : missing;
  }

  List<_DraftStation> get _stations {
    final starboard =
        ref.read(activeSurveyProvider).alongsideSide == 'starboard';
    final codes = starboard
        ? const ['FS', 'MS', 'AS', 'FP', 'MP', 'AP']
        : const ['FP', 'MP', 'AP', 'FS', 'MS', 'AS'];
    return codes
        .asMap()
        .entries
        .map((entry) {
          final code = entry.value;
          final side = code.endsWith('S') ? 'Starboard' : 'Port';
          final area = code.startsWith('F')
              ? 'Forward'
              : code.startsWith('A')
              ? 'Aft'
              : 'Mid';
          return _DraftStation(
            stepText: '${entry.key + 1} OF 6',
            title: '$area - $side ($code)',
            code: code,
            pinFraction: area == 'Aft'
                ? 0.82
                : area == 'Forward'
                ? 0.18
                : 0.50,
          );
        })
        .toList(growable: false);
  }

  Future<void> _captureAndExtract(ImageSource source) async {
    final stations = _stations;
    final currentStation = stations[_activeStationIndex];
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1920,
      );
      if (file == null || !mounted) return;

      setState(() => _isProcessingOcr = true);
      final ocrResult = await ref
          .read(draftOcrServiceProvider)
          .analyzeImage(file.path, stationCode: currentStation.code);

      if (!mounted) return;
      setState(() => _isProcessingOcr = false);

      final parsed = ocrResult.parsedReading;
      final window = _windows.putIfAbsent(
        currentStation.code,
        () => DraftStability(toleranceM: AppConfig.draftStabilityToleranceM),
      );
      if (parsed != null) {
        window.add(
          DraftSample(
            parsed,
            DateTime.now(),
            confidence: ocrResult.confidence > 0
                ? ocrResult.confidence / 100
                : null,
          ),
        );
        final samples = window.samples.map((sample) => sample.value).toList();
        final stable = window.isStable;
        if (!stable) {
          if (mounted) {
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Sample ${samples.length} captured at ${DateTime.now().toLocal()}. ${window.rejected.length} rejected. Repeat until three readings agree within ${window.toleranceM} m.',
                ),
              ),
            );
          }
          return;
        }
        final mean = window.mean!;
        final saved = await context.pushNamed<bool>(
          RouteNames.detectedReading,
          extra: {
            'stationCode': currentStation.code,
            'station': currentStation.title,
            'reading': mean.toStringAsFixed(2),
            'confidence': ocrResult.confidence,
            'imagePath': ocrResult.imagePath,
            'imageSha256': ocrResult.imageSha256,
            'rawOcrText': ocrResult.rawOcrText,
            'extractionMetadata': ocrResult.extractionMetadata,
            'sampleReadings': List<double>.from(samples),
          },
        );
        if (saved == true && mounted) {
          _windows.remove(currentStation.code);
          if (_activeStationIndex < stations.length - 1) {
            setState(() => _activeStationIndex++);
          } else {
            context.pushNamed(RouteNames.draftReadingsSummary);
          }
        }
        return;
      }

      final saved = await context.pushNamed<bool>(
        RouteNames.detectedReading,
        extra: {
          'stationCode': currentStation.code,
          'station': currentStation.title,
          'reading': ocrResult.parsedReading != null
              ? ocrResult.parsedReading!.toStringAsFixed(2)
              : '',
          'confidence': ocrResult.confidence,
          'imagePath': ocrResult.imagePath,
          'imageSha256': ocrResult.imageSha256,
          'rawOcrText': ocrResult.rawOcrText,
          'extractionMetadata': ocrResult.extractionMetadata,
        },
      );

      if (saved == true && mounted) {
        if (_activeStationIndex < stations.length - 1) {
          setState(() => _activeStationIndex++);
        } else {
          context.pushNamed(RouteNames.draftReadingsSummary);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessingOcr = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not capture/analyze image: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _openLiveCamera() async {
    final station = _stations[_activeStationIndex];
    final saved = await context.pushNamed<bool>(
      RouteNames.liveDraftCamera,
      extra: {'stationCode': station.code, 'stationName': station.title},
    );
    if (!mounted || saved != true) return;
    if (_activeStationIndex < _stations.length - 1) {
      setState(() => _activeStationIndex++);
    } else {
      context.pushNamed(RouteNames.draftReadingsSummary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStation = _stations[_activeStationIndex];
    final surveyState = ref.watch(activeSurveyProvider);
    final stations = _stations;
    final currentSamples =
        _windows[currentStation.code]?.samples
            .map((sample) => sample.value)
            .toList() ??
        const <double>[];
    final capturedCount = stations
        .where((s) => surveyState.readings.containsKey(s.code))
        .length;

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
        leading: AsyncIconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, size: 24),
          tooltip: 'Back',
        ),
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Container(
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
                              const SizedBox(height: 4),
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
                              const SizedBox(height: 16),

                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: List.generate(stations.length, (i) {
                                  final st = stations[i];
                                  final rec = surveyState.readings[st.code];
                                  final isSelected = i == _activeStationIndex;
                                  return ChoiceChip(
                                    label: Text(
                                      rec != null
                                          ? '${st.code}: ${rec.reading.toStringAsFixed(2)}m'
                                          : st.code,
                                    ),
                                    selected: isSelected,
                                    selectedColor: AppColors.oceanBlue,
                                    labelStyle: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                    onSelected: (_) {
                                      setState(() => _activeStationIndex = i);
                                    },
                                  );
                                }),
                              ),
                              const SizedBox(height: 20),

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
                              const SizedBox(height: 20),
                              const Text(
                                'Capture repeated draft samples\nfor a stable mean reading.',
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
                                'The reading stays red until successive samples agree.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 20),

                              SizedBox(
                                height: 52,
                                width: double.infinity,
                                child: AsyncFilledButton.icon(
                                  onPressed: _isProcessingOcr
                                      ? null
                                      : _openLiveCamera,
                                  icon: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 22,
                                  ),
                                  label: const Text(
                                    'Capture Drafts',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        AppColors.referenceActionBlue,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                              if (currentSamples.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: currentSamples.length >= 3
                                        ? const Color(0xFFEAF8EF)
                                        : const Color(0xFFFFF7E6),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: currentSamples.length >= 3
                                          ? const Color(0xFF9AD7AE)
                                          : const Color(0xFFF1C56B),
                                    ),
                                  ),
                                  child: Text(
                                    'Samples: ${currentSamples.map((value) => value.toStringAsFixed(2)).join(' • ')}\n${currentSamples.length >= 3 ? 'Check stability, then confirm the mean.' : 'Capture at least three samples.'}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),

                              SizedBox(
                                height: 52,
                                width: double.infinity,
                                child: AsyncOutlinedButton.icon(
                                  onPressed: _isProcessingOcr
                                      ? null
                                      : () => _captureAndExtract(
                                          ImageSource.gallery,
                                        ),
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: 22,
                                  ),
                                  label: const Text(
                                    'Select Photo from Gallery',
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

                              if (capturedCount > 0) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 48,
                                  width: double.infinity,
                                  child: AsyncTextButton.icon(
                                    onPressed: () {
                                      context.pushNamed(
                                        RouteNames.draftReadingsSummary,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                    ),
                                    label: Text(
                                      'Review Captured Readings ($capturedCount/${stations.length})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            if (_isProcessingOcr)
              Container(
                color: Colors.black.withValues(alpha: 0.45),
                child: const Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 14),
                          Text(
                            'Extracting draft reading via OCR...',
                            style: TextStyle(fontWeight: FontWeight.w700),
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
        const totalHeight = 160.0;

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
                painter: _ShipPainter(fpX: fpX, mpX: mpX, apX: apX),
              ),
              Positioned(
                left: fpX - 22,
                top: 112,
                child: _StationPinBadge(
                  label: 'FWD',
                  isSelected:
                      activeStationIndex == 0 || activeStationIndex == 1,
                  onTap: () => onSelectStation(0),
                ),
              ),
              Positioned(
                left: apX - 22,
                top: 112,
                child: _StationPinBadge(
                  label: 'AFT',
                  isSelected:
                      activeStationIndex == 2 || activeStationIndex == 3,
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
      child: Container(
        width: 44,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.referenceActionBlue
              : const Color(0xFFE3EDF6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.oceanBlue : const Color(0xFFBBD0E4),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ShipPainter extends CustomPainter {
  const _ShipPainter({required this.fpX, required this.mpX, required this.apX});

  final double fpX;
  final double mpX;
  final double apX;

  @override
  void paint(Canvas canvas, Size size) {
    final hullPaint = Paint()
      ..color = const Color(0xFF143D66)
      ..style = PaintingStyle.fill;

    final hullPath = Path()
      ..moveTo(size.width * 0.08, 66)
      ..lineTo(size.width * 0.16, 102)
      ..lineTo(size.width * 0.86, 102)
      ..lineTo(size.width * 0.92, 66)
      ..close();
    canvas.drawPath(hullPath, hullPaint);

    final cabinPaint = Paint()
      ..color = const Color(0xFFCFDCE8)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.68, 36, size.width * 0.16, 30),
        const Radius.circular(4),
      ),
      cabinPaint,
    );

    final waterPaint = Paint()
      ..color = const Color(0xFF68AEE8)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.width * 0.04, 102),
      Offset(size.width * 0.96, 102),
      waterPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ShipPainter oldDelegate) => false;
}
