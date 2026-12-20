class DraftOcrParse {
  const DraftOcrParse({required this.reading, this.confidence = 0});
  final double? reading;
  // Text parsing does not measure OCR confidence. Zero means uncalibrated.
  final int confidence;
}

abstract final class DraftTextParser {
  static DraftOcrParse extract(String rawText) {
    final text = rawText
        .replaceAll(',', '.')
        .replaceAllMapped(RegExp(r'(?<=\d\.\d?)[oO]'), (_) => '0')
        .trim();
    final candidates = <double>{};
    // Reject numbers embedded in IDs and reject conflicting numeric marks.
    for (final line in text.split(RegExp(r'[\r\n]+'))) {
      if (RegExp(
        r'\b(?:IMO|ID|SERIAL|REF)\b',
        caseSensitive: false,
      ).hasMatch(line))
        continue;
      final decimals = RegExp(
        r'(?<![\w.])(\d{1,2}\.\d{1,2})(?![\w.])',
      ).allMatches(line);
      for (final match in decimals) {
        final value = double.tryParse(match.group(1)!);
        if (value != null && value >= 0.5 && value <= 25) candidates.add(value);
      }
      if (decimals.isEmpty) {
        for (final match in RegExp(
          r'\b(\d{1,2})\s*[mM]\s*(?:0?(\d))?\b',
        ).allMatches(line)) {
          final value =
              int.parse(match.group(1)!) +
              (int.tryParse(match.group(2) ?? '') ?? 0) / 10;
          if (value >= 0.5 && value <= 25) candidates.add(value);
        }
      }
      // Compact numbers are accepted only when the entire line is a mark.
      if (RegExp(r'^\d{3,4}$').hasMatch(line.trim())) {
        final value = int.parse(line.trim()) / 100;
        if (value >= 0.5 && value <= 25) candidates.add(value);
      }
    }
    return DraftOcrParse(
      reading: candidates.length == 1 ? candidates.single : null,
    );
  }
}
