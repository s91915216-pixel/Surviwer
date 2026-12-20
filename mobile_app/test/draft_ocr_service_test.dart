import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/features/draft_survey/domain/services/draft_ocr_service.dart';

void main() {
  test('extracts decimal draft reading from OCR text', () {
    final res = DraftOcrService.extractReadingFromText('FWD PORT 9.42 M');
    expect(res.reading, 9.42);
    expect(res.confidence, 0);
  });

  test('extracts hull meter mark notation', () {
    final res = DraftOcrService.extractReadingFromText('10M 4');
    expect(res.reading, 10.4);
    expect(res.confidence, 0);
  });

  test('returns null when no valid draft reading is present', () {
    final res = DraftOcrService.extractReadingFromText('NO NUMBERS HERE');
    expect(res.reading, isNull);
    expect(res.confidence, 0);
  });
}
