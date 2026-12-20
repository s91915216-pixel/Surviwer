import 'dart:async';
import '../../domain/services/draft_stability.dart';
import '../../../../app/config/app_config.dart';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class LiveDraftCameraPage extends ConsumerStatefulWidget {
  const LiveDraftCameraPage({
    super.key,
    required this.stationCode,
    required this.stationName,
  });

  final String stationCode;
  final String stationName;

  @override
  ConsumerState<LiveDraftCameraPage> createState() =>
      _LiveDraftCameraPageState();
}

class _LiveDraftCameraPageState extends ConsumerState<LiveDraftCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  Timer? _sampleTimer;
  Timer? _finishTimer;
  final _window = DraftStability(
    toleranceM: AppConfig.draftStabilityToleranceM,
  );
  List<double> get _samples =>
      _window.samples.map((sample) => sample.value).toList();
  int _cameraGeneration = 0;
  bool _isInitializing = true;
  bool _isCapturing = false;
  bool _isTakingSample = false;
  bool _isRecordingEvidence = false;
  String _status = 'Position the draft mark and start capture.';
  String? _lastImagePath;
  String? _lastImageSha256;
  String? _lastOcrText;
  String? _lastVideoPath;
  int _lastConfidence = 0;
  Map<String, dynamic> _lastExtractionMetadata = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraGeneration++;
    WidgetsBinding.instance.removeObserver(this);
    _stopTimers();
    final old = _controller;
    _controller = null;
    old?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _cameraGeneration++;
      _stopTimers();
      _isCapturing = false;
      _isRecordingEvidence = false;
      final old = _controller;
      _controller = null;
      old?.dispose();
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    final generation = ++_cameraGeneration;
    if (mounted) setState(() => _isInitializing = true);
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('No camera is available on this device.');
      }
      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted || generation != _cameraGeneration) {
        await controller.dispose();
        return;
      }
      await _controller?.dispose();
      setState(() {
        _controller = controller;
        _isInitializing = false;
        _status = 'Ready. Capture runs for 16 seconds at 2-second intervals.';
      });
    } catch (error) {
      if (mounted && generation == _cameraGeneration) {
        setState(() {
          _isInitializing = false;
          _status =
              'Camera unavailable. Allow camera access in Settings, then tap Retry.';
        });
      }
    }
  }

  void _startCapture() {
    if (_isCapturing || _controller?.value.isInitialized != true) return;
    setState(() {
      _window.clear();
      _lastVideoPath = null;
      _lastImagePath = null;
      _isCapturing = true;
      _status = 'Reading draft mark… sample 1 will start now.';
    });
    _captureSample();
    _sampleTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _captureSample(),
    );
    _finishTimer = Timer(const Duration(seconds: 16), _finishCapture);
  }

  Future<void> _captureSample() async {
    final controller = _controller;
    if (!_isCapturing ||
        _isTakingSample ||
        controller?.value.isInitialized != true) {
      return;
    }
    _isTakingSample = true;
    try {
      final image = await controller!.takePicture();
      final result = await ref
          .read(draftOcrServiceProvider)
          .analyzeImage(image.path, stationCode: widget.stationCode);
      if (!mounted || !_isCapturing) return;
      if (!identical(controller, _controller)) return;
      final reading = result.parsedReading;
      _lastImagePath = result.imagePath;
      _lastImageSha256 = result.imageSha256;
      _lastOcrText = result.rawOcrText;
      _lastConfidence = result.confidence;
      _lastExtractionMetadata = result.extractionMetadata;
      if (reading == null) {
        setState(
          () => _status = 'No reliable draft mark in this sample; continuing…',
        );
        return;
      }
      _window.add(
        DraftSample(
          reading,
          DateTime.now(),
          confidence: result.confidence > 0 ? result.confidence / 100 : null,
        ),
      );
      final stable = _isStable;
      final mean = _mean;
      setState(() {
        _status = stable
            ? 'Stable reading achieved. Mean ${mean.toStringAsFixed(2)} m; verification will open when capture ends.'
            : 'Reading ${reading.toStringAsFixed(2)} m • ${_samples.length} samples collected';
      });
    } catch (error) {
      if (mounted) {
        setState(() => _status = 'Sample failed; continuing safely…');
      }
    } finally {
      _isTakingSample = false;
    }
  }

  bool get _isStable => _window.isStable;
  double get _mean => _window.mean ?? 0;

  void _finishCapture() {
    if (!_isCapturing) return;
    _stopTimers();
    setState(() => _isCapturing = false);
    if (_samples.isEmpty) {
      setState(
        () => _status =
            'No readable samples were captured. Try again with the mark in focus.',
      );
      return;
    }
    if (!_isStable) {
      setState(
        () => _status =
            'Reading did not stabilise. Capture again with the camera steady.',
      );
      return;
    }
    final generation = _cameraGeneration;
    _recordShortEvidenceVideo().then((_) {
      if (mounted && generation == _cameraGeneration) _askForVerification();
    });
  }

  Future<void> _recordShortEvidenceVideo() async {
    final controller = _controller;
    if (controller?.value.isInitialized != true ||
        controller!.value.isRecordingVideo) {
      return;
    }
    while (_isTakingSample) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted || !identical(controller, _controller)) return;
    try {
      setState(() {
        _isRecordingEvidence = true;
        _status = 'Recording short draft evidence video…';
      });
      await controller.startVideoRecording();
      await Future<void>.delayed(const Duration(seconds: 5));
      if (!mounted || !identical(controller, _controller)) return;
      final video = await controller.stopVideoRecording();
      _lastVideoPath = video.path;
      if (mounted) {
        setState(() {
          _isRecordingEvidence = false;
          _status =
              'Video evidence captured. Open verification to confirm the reading.';
        });
      }
    } catch (_) {
      if (controller.value.isRecordingVideo) {
        try {
          await controller.stopVideoRecording();
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _isRecordingEvidence = false;
          _status =
              'Video was unavailable; photo and OCR evidence are still ready.';
        });
      }
    }
  }

  Future<void> _askForVerification() async {
    if (!mounted || _controller == null) return;
    final saved = await context.pushNamed<bool>(
      RouteNames.detectedReading,
      extra: {
        'stationCode': widget.stationCode,
        'station': widget.stationName,
        'reading': _mean.toStringAsFixed(2),
        'confidence': _lastConfidence,
        'imagePath': _lastImagePath,
        'videoPath': _lastVideoPath,
        'imageSha256': _lastImageSha256,
        'rawOcrText': _lastOcrText,
        'extractionMetadata': _lastExtractionMetadata,
        'sampleReadings': List<double>.from(_samples),
      },
    );
    if (mounted && saved == true) context.pop(true);
  }

  void _stopTimers() {
    _sampleTimer?.cancel();
    _finishTimer?.cancel();
    _sampleTimer = null;
    _finishTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final previewReady = controller?.value.isInitialized == true;
    final indicatorColor = _isStable
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);
    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        title: Text('Capture Drafts • ${widget.stationCode}'),
        leading: IconButton(
          onPressed: () => context.pop(false),
          icon: const Icon(Icons.close),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (previewReady)
                    CameraPreview(controller!)
                  else
                    const ColoredBox(
                      color: Colors.black,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: 150,
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: indicatorColor, width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isStable
                                ? Icons.check_circle
                                : Icons.visibility_outlined,
                            color: indicatorColor,
                            size: 34,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _samples.isEmpty
                                ? '—'
                                : '${_mean.toStringAsFixed(2)} m',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_samples.length} samples • ${_window.rejected.length} rejected\n${_window.samples.isEmpty ? '' : _window.samples.last.capturedAt.toLocal().toIso8601String()}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isStable ? 'STABLE' : 'READING',
                            style: TextStyle(
                              color: indicatorColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                children: [
                  Text(
                    _status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!previewReady && !_isInitializing)
                    TextButton(
                      onPressed: _initializeCamera,
                      child: const Text('Retry camera'),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed:
                          !_isInitializing &&
                              previewReady &&
                              !_isCapturing &&
                              !_isRecordingEvidence
                          ? _startCapture
                          : null,
                      icon: Icon(
                        _isCapturing
                            ? Icons.timelapse
                            : Icons.videocam_outlined,
                      ),
                      label: Text(
                        _isCapturing
                            ? 'Capturing…'
                            : (_isRecordingEvidence
                                  ? 'Saving video…'
                                  : 'Capture Drafts'),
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
  }
}
