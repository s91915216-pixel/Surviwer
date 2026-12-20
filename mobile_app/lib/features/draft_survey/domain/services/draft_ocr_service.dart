import 'draft_text_parser.dart';
export 'draft_text_parser.dart' show DraftOcrParse;
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

class DraftOcrResult {
  const DraftOcrResult({
    required this.imagePath,
    required this.imageSha256,
    required this.rawOcrText,
    required this.parsedReading,
    required this.confidence,
    this.extractionMetadata = const {},
  });

  final String imagePath;
  final String imageSha256;
  final String rawOcrText;
  final double? parsedReading;
  final int confidence;
  final Map<String, dynamic> extractionMetadata;
}

class _RecognizedPass {
  const _RecognizedPass({
    required this.rawText,
    required this.reading,
    required this.confidence,
    required this.score,
    this.metadata = const {},
  });

  final String rawText;
  final double? reading;
  final int confidence;
  final double score;
  final Map<String, dynamic> metadata;
}

class DraftOcrService {
  const DraftOcrService();

  Future<DraftOcrResult> analyzeImage(
    String imagePath, {
    String? stationCode,
  }) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final digest = sha256.convert(bytes).toString();
    final decoded = img.decodeImage(bytes);
    if (decoded == null)
      throw StateError('This image cannot be read. Capture the mark again.');
    final upright = img.bakeOrientation(decoded);
    if (stationCode != null &&
        !['FP', 'FS', 'MP', 'MS', 'AP', 'AS'].contains(stationCode))
      throw ArgumentError('Unknown draft station.');

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    File? enhancedFile;
    File? normalizedFile;

    try {
      final normalizedBytes = img.encodeJpg(upright, quality: 96);
      normalizedFile = File(
        '${Directory.systemTemp.path}/draft_ocr_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await normalizedFile.writeAsBytes(normalizedBytes);
      final originalRecognized = await recognizer.processImage(
        InputImage.fromFilePath(normalizedFile.path),
      );
      var bestPass = _evaluateRecognized(
        originalRecognized,
        upright,
        stationCode,
      );

      // Run a second pass on a sharpened, high-contrast grayscale copy to
      // recover readings from wave/motion blur or low-contrast hull marks.
      enhancedFile = await _createEnhancedImageFile(normalizedBytes);
      if (enhancedFile != null) {
        final enhancedRecognized = await recognizer.processImage(
          InputImage.fromFilePath(enhancedFile.path),
        );
        final enhancedPass = _evaluateRecognized(
          enhancedRecognized,
          upright,
          stationCode,
        );
        if (bestPass.reading != null &&
            enhancedPass.reading != null &&
            (bestPass.reading! - enhancedPass.reading!).abs() > 0.01) {
          bestPass = _RecognizedPass(
            rawText:
                bestPass.rawText + '\nEnhanced pass: ' + enhancedPass.rawText,
            reading: null,
            confidence: 0,
            score: 0,
          );
        } else if (_isBetterPass(enhancedPass, bestPass)) {
          bestPass = enhancedPass;
        }
      }

      return DraftOcrResult(
        imagePath: imagePath,
        imageSha256: digest,
        rawOcrText: bestPass.rawText,
        parsedReading: bestPass.reading,
        confidence: bestPass.confidence,
        extractionMetadata: {
          ...bestPass.metadata,
          'station': stationCode,
          'confidence_calibrated': false,
          'orientation_normalized': true,
        },
      );
    } finally {
      await recognizer.close();
      if (enhancedFile != null && await enhancedFile.exists()) {
        try {
          await enhancedFile.delete();
        } catch (_) {}
      }
      if (normalizedFile != null && await normalizedFile.exists()) {
        try {
          await normalizedFile.delete();
        } catch (_) {
          /* Temporary OCR derivative; OS cache cleanup remains a fallback. */
        }
      }
    }
  }

  _RecognizedPass _evaluateRecognized(
    RecognizedText recognized,
    img.Image image,
    String? station,
  ) {
    final lines = recognized.blocks.expand((block) => block.lines).where((
      line,
    ) {
      final center = line.boundingBox.center;
      return center.dx >= image.width * 0.15 &&
          center.dx <= image.width * 0.85 &&
          center.dy >= image.height * 0.15 &&
          center.dy <= image.height * 0.85 &&
          line.boundingBox.height >= 6;
    }).toList();
    final candidates = lines
        .where((line) => extractReadingFromText(line.text).reading != null)
        .toList();
    final parsed = extractReadingFromText(
      lines.map((line) => line.text).join('\n'),
    );
    final measured = candidates
        .map((line) => line.confidence)
        .whereType<double>()
        .where((v) => v.isFinite && v >= 0 && v <= 1)
        .toList();
    final confidence = measured.isEmpty
        ? 0
        : (measured.reduce(math.min) * 100).round();
    var luminance = 0.0;
    var clipped = 0;
    var pixels = 0;
    for (
      var y = (image.height * 0.15).round();
      y < image.height * 0.85;
      y += math.max(1, image.height ~/ 30)
    ) {
      for (
        var x = (image.width * 0.15).round();
        x < image.width * 0.85;
        x += math.max(1, image.width ~/ 30)
      ) {
        final pixel = image.getPixel(x, y);
        final light = 0.2126 * pixel.r + 0.7152 * pixel.g + 0.0722 * pixel.b;
        luminance += light;
        pixels++;
        if (light < 20 || light > 240) clipped++;
      }
    }
    final exposureOk = pixels > 0 && clipped / pixels < 0.8;
    final box = candidates.length == 1 ? candidates.single.boundingBox : null;
    return _RecognizedPass(
      rawText: recognized.text.trim(),
      reading: exposureOk && (confidence == 0 || confidence >= 80)
          ? parsed.reading
          : null,
      confidence: confidence,
      score: candidates.isEmpty ? 0 : candidates.first.boundingBox.height,
      metadata: {
        'station': station,
        'suggested_candidate': parsed.reading,
        'roi': [0.15, 0.15, 0.85, 0.85],
        'selected_box': box == null
            ? null
            : [box.left, box.top, box.right, box.bottom],
        'engine_confidence_available': measured.isNotEmpty,
        'brightness': pixels == 0 ? null : luminance / pixels,
        'clipped_fraction': pixels == 0 ? null : clipped / pixels,
        'exposure_accepted': exposureOk,
      },
    );
  }

  ({double? reading, int confidence, Map<String, dynamic> metadata})
  assessRecognizedText(
    RecognizedText recognized,
    img.Image uprightImage, {
    String? stationCode,
  }) {
    final pass = _evaluateRecognized(recognized, uprightImage, stationCode);
    return (
      reading: pass.reading,
      confidence: pass.confidence,
      metadata: pass.metadata,
    );
  }

  bool _isBetterPass(_RecognizedPass candidate, _RecognizedPass current) {
    if (candidate.reading == null) return false;
    if (current.reading == null) return true;
    if (candidate.confidence != current.confidence) {
      return candidate.confidence > current.confidence;
    }
    return candidate.score > current.score;
  }

  Future<File?> _createEnhancedImageFile(Uint8List bytes) async {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;

      var processed = decoded;
      processed = img.grayscale(processed);
      processed = img.contrast(processed, contrast: 145);
      processed = img.convolution(
        processed,
        filter: const [0, -1, 0, -1, 5, -1, 0, -1, 0],
      );

      final outFile = File(
        '${Directory.systemTemp.path}/ocr_enhanced_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await outFile.writeAsBytes(img.encodeJpg(processed, quality: 92));
      return outFile;
    } catch (_) {
      return null;
    }
  }

  static DraftOcrParse extractReadingFromText(String rawText) =>
      DraftTextParser.extract(rawText);
}
