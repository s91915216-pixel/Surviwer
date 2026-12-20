import 'package:surviwer/core/widgets/async_action_button.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class DetectedReadingPage extends ConsumerStatefulWidget {
  const DetectedReadingPage({
    super.key,
    required this.stationCode,
    required this.stationName,
    this.initialReading = '',
    this.confidence = 0,
    this.extractionMetadata = const {},
    this.imagePath,
    this.videoPath,
    this.imageSha256,
    this.rawOcrText,
    this.sampleReadings = const [],
  });

  final String stationCode;
  final String stationName;
  final String initialReading;
  final int confidence;
  final Map<String, dynamic> extractionMetadata;
  final String? imagePath;
  final String? videoPath;
  final String? imageSha256;
  final String? rawOcrText;
  final List<double> sampleReadings;

  @override
  ConsumerState<DetectedReadingPage> createState() =>
      _DetectedReadingPageState();
}

class _DetectedReadingPageState extends ConsumerState<DetectedReadingPage> {
  late final TextEditingController _readingController;
  bool _isSaving = false;
  final _reasonController = TextEditingController();
  String? _reasonError;

  @override
  void initState() {
    super.initState();
    _readingController = TextEditingController(text: widget.initialReading);
  }

  @override
  void dispose() {
    _readingController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _confirmReading() async {
    final parsed = double.tryParse(_readingController.text.trim());
    if (parsed == null || !parsed.isFinite || parsed < 0 || parsed > 30) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a finite draft reading (0.00 – 30.00 m).',
          ),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    final suggested = double.tryParse(widget.initialReading);
    final isEdited = suggested == null || (parsed - suggested).abs() > 0.001;
    if (isEdited && _reasonController.text.trim().length < 3) {
      setState(
        () => _reasonError =
            'Explain the manual entry or correction (at least 3 characters).',
      );
      return;
    }
    setState(() => _isSaving = true);

    try {
      await ref
          .read(activeSurveyProvider.notifier)
          .saveStationReading(
            stationCode: widget.stationCode,
            stationName: widget.stationName,
            reading: parsed,
            confidence: widget.confidence,
            extractionMetadata: widget.extractionMetadata,
            imagePath: widget.imagePath,
            videoPath: widget.videoPath,
            imageSha256: widget.imageSha256,
            rawOcrText: widget.rawOcrText,
            suggestedReading: suggested,
            sampleReadings: widget.sampleReadings,
            isManualOverride: isEdited,
            correctionReason: isEdited ? _reasonController.text.trim() : null,
          );

      if (!mounted) return;
      setState(() => _isSaving = false);
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Evidence was not saved. Retry: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasReading = _readingController.text.trim().isNotEmpty;
    final hasPhoto =
        widget.imagePath != null && File(widget.imagePath!).existsSync();
    final hasVideo =
        widget.videoPath != null && File(widget.videoPath!).existsSync();

    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: Text(
          'Detected • ${widget.stationCode}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: AsyncIconButton(
          onPressed: () => Navigator.of(context).pop(false),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.stationName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),

                if (hasPhoto)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(widget.imagePath!),
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    height: 120,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'No photo attached',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                if (hasVideo) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF4FE),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.videocam_outlined,
                          color: AppColors.oceanBlue,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Short video evidence attached and will sync with this reading.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (widget.rawOcrText != null &&
                    widget.rawOcrText!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'OCR Extracted Text: ${widget.rawOcrText!.replaceAll('\n', ' | ')}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: hasReading
                        ? const Color(0xFFF0FAF4)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: hasReading
                          ? const Color(0xFFBBE8D0)
                          : const Color(0xFFFCD34D),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        hasReading
                            ? 'Detected Draft Reading'
                            : 'No Numeric Draft Mark Detected — Enter Manually',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: hasReading
                              ? const Color(0xFF0F5A38)
                              : const Color(0xFF92400E),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            hasReading ? _readingController.text.trim() : '--',
                            style: TextStyle(
                              color: hasReading
                                  ? const Color(0xFF08A65A)
                                  : const Color(0xFFB45309),
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'm',
                            style: TextStyle(
                              color: hasReading
                                  ? const Color(0xFF08A65A)
                                  : const Color(0xFFB45309),
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.confidence == 0
                            ? 'OCR confidence is uncalibrated. Verify the mark before saving.'
                            : 'OCR Confidence: ${widget.confidence}%',
                        style: const TextStyle(
                          color: Color(0xFF1677C8),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  'Confirm or Edit Reading',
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
                          keyboardType: const TextInputType.numberWithOptions(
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
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'e.g. 9.40',
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const Text(
                        'meters',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _reasonController,
                  decoration: InputDecoration(
                    labelText: 'Reason for manual entry / correction',
                    errorText: _reasonError,
                  ),
                  onChanged: (_) {
                    if (_reasonError != null)
                      setState(() => _reasonError = null);
                  },
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: AsyncFilledButton(
                    onPressed: _isSaving ? null : _confirmReading,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.referenceActionBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Confirm & Save Reading',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
