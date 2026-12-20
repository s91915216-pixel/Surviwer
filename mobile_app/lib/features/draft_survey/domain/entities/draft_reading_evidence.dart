enum DraftReadingReviewAction { accepted, corrected, rejected }

class DraftReadingObservation {
  const DraftReadingObservation({
    required this.id,
    required this.surveyId,
    required this.station,
    required this.capturedAt,
    required this.source,
    this.imagePath,
    this.videoPath,
    this.imageSha256,
    this.rawOcrText,
    this.suggestedReading,
    this.confidence,
    this.modelVersion,
    this.extractionMetadata,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? capturedAt;

  final String id;
  final String surveyId;
  final String station;
  final DateTime capturedAt;
  final String? imagePath;
  final String? videoPath;
  final String? imageSha256;
  final String? rawOcrText;
  final double? suggestedReading;
  final double? confidence;
  final String? modelVersion;
  final Map<String, dynamic>? extractionMetadata;
  final String source;
  final DateTime createdAt;
}

class DraftReadingReview {
  const DraftReadingReview({
    required this.id,
    required this.observationId,
    required this.surveyId,
    required this.station,
    required this.action,
    required this.reviewedAt,
    this.reviewedReading,
    this.correctionReason,
    this.reviewerId,
    this.reviewerRole,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? reviewedAt;

  final String id;
  final String observationId;
  final String surveyId;
  final String station;
  final DraftReadingReviewAction action;
  final double? reviewedReading;
  final String? correctionReason;
  final String? reviewerId;
  final String? reviewerRole;
  final DateTime reviewedAt;
  final DateTime createdAt;
}
