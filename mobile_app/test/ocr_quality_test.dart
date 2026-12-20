import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:surviwer/features/draft_survey/domain/services/draft_ocr_service.dart';

void main() {
  const service = DraftOcrService();
  img.Image frame(int brightness) {
    final image = img.Image(width: 100, height: 100);
    for (var y = 0; y < 100; y++) {
      for (var x = 0; x < 100; x++) {
        image.setPixelRgb(x, y, brightness, brightness, brightness);
      }
    }
    return image;
  }

  TextLine line(
    String text, {
    Rect box = const Rect.fromLTWH(20, 20, 60, 15),
    double? confidence = 0.96,
  }) => TextLine(
    text: text,
    elements: [],
    boundingBox: box,
    recognizedLanguages: [],
    cornerPoints: [],
    confidence: confidence,
    angle: 0,
  );
  RecognizedText recognized(List<TextLine> lines) => RecognizedText(
    text: lines.map((l) => l.text).join('\n'),
    blocks: [
      TextBlock(
        text: lines.map((l) => l.text).join('\n'),
        lines: lines,
        boundingBox: const Rect.fromLTWH(0, 0, 100, 100),
        recognizedLanguages: [],
        cornerPoints: [],
      ),
    ],
  );
  test(
    'confidence is measured by the engine and station/box provenance is retained',
    () {
      final result = service.assessRecognizedText(
        recognized([line('9.42 M')]),
        frame(140),
        stationCode: 'FP',
      );
      expect(result.reading, 9.42);
      expect(result.confidence, 96);
      expect(result.metadata['station'], 'FP');
      expect(result.metadata['selected_box'], [20, 20, 80, 35]);
    },
  );
  test(
    'numbers outside the capture region do not compete with the draft mark',
    () {
      final result = service.assessRecognizedText(
        recognized([
          line('9.42 M'),
          line('10.25', box: const Rect.fromLTWH(0, 0, 10, 10)),
        ]),
        frame(140),
      );
      expect(result.reading, 9.42);
    },
  );
  test('conflicting marks within the region require manual verification', () {
    expect(
      service
          .assessRecognizedText(
            recognized([line('9.42'), line('10.25')]),
            frame(140),
          )
          .reading,
      isNull,
    );
  });
  test(
    'unreadable exposure and low engine confidence do not yield accepted suggestions',
    () {
      expect(
        service
            .assessRecognizedText(recognized([line('9.42')]), frame(0))
            .reading,
        isNull,
      );
      expect(
        service
            .assessRecognizedText(
              recognized([line('9.42', confidence: 0.4)]),
              frame(140),
            )
            .reading,
        isNull,
      );
    },
  );
  test(
    'platforms without engine confidence never receive fabricated confidence',
    () {
      final result = service.assessRecognizedText(
        recognized([line('9.42', confidence: null)]),
        frame(140),
      );
      expect(result.confidence, 0);
      expect(result.metadata['engine_confidence_available'], isFalse);
    },
  );
}
