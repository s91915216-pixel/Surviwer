import 'package:surviwer/core/widgets/async_action_button.dart';
import 'dart:typed_data';
import '../../../../core/network/api_client.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class SurveyReportPage extends ConsumerWidget {
  const SurveyReportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final survey = ref.watch(activeSurveyProvider);
    final calc = survey.calculation;
    final numFmt = NumberFormat('#,##0');

    final blText = survey.blCargoMt != null
        ? '${numFmt.format(survey.blCargoMt!.round())} MT'
        : 'Not Entered';
    final draftCargoText =
        '${numFmt.format(survey.draftSurveyCargoMt.round())} MT';
    final shoreText = survey.shoreScaleCargoMt != null
        ? '${numFmt.format(survey.shoreScaleCargoMt!.round())} MT'
        : 'Not Entered';

    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'Survey Report',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          AsyncIconButton(
            tooltip: 'Share PDF report',
            onPressed: () => _sharePdf(context, ref, survey),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
        leading: AsyncIconButton(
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
          color: AppColors.background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF4FE),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.directions_boat_filled,
                          color: AppColors.primaryNavy,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vessel Draft Survey Report',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              survey.ship.name,
                              style: const TextStyle(
                                color: AppColors.oceanBlue,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'IMO: ${survey.ship.imo} • ${survey.formattedDate} • ${survey.port}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: 14),

                  const Text(
                    'DRAFT READINGS (M)',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2EAF2)),
                    ),
                    child: Column(
                      children: [
                        _tableDataRow(
                          leftCode: 'FP',
                          leftDraft: survey.fp.toStringAsFixed(2),
                          rightCode: 'FS',
                          rightDraft: survey.fs.toStringAsFixed(2),
                        ),
                        const Divider(height: 1, color: Color(0xFFE2EAF2)),
                        _tableDataRow(
                          leftCode: 'AP',
                          leftDraft: survey.ap.toStringAsFixed(2),
                          rightCode: 'AS',
                          rightDraft: survey.asDraft.toStringAsFixed(2),
                        ),
                        const Divider(height: 1, color: Color(0xFFE2EAF2)),
                        _tableDataRow(
                          leftCode: 'MP',
                          leftDraft: survey.mp.toStringAsFixed(2),
                          leftIsAuto: !survey.readings.containsKey('MP'),
                          rightCode: 'MS',
                          rightDraft: survey.ms.toStringAsFixed(2),
                          rightIsAuto: !survey.readings.containsKey('MS'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'HYDROSTATIC SUMMARY',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _hydroRow(
                    'Quarter Mean Draft',
                    '${calc.quarterMeanDraft.toStringAsFixed(2)} m',
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow(
                    'Final Displacement',
                    '${numFmt.format(calc.finalDisplacement.round())} MT',
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow(
                    'Trim (A/F)',
                    '${calc.realTrim.abs().toStringAsFixed(2)} m (${calc.realTrim >= 0 ? 'Aft' : 'Fwd'})',
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow('Hull Deflection', calc.hogSag),
                  const SizedBox(height: 20),

                  const Text(
                    'CARGO & FINANCIAL RECONCILIATION',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _hydroRow('Total Cargo Uplift (B/L)', blText),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow('Total Cargo (Draft Survey)', draftCargoText),
                  const Divider(height: 1, color: AppColors.divider),
                  _hydroRow('Cargo Figure (Shore Scale)', shoreText),
                  if (survey.discrepancyMt != null &&
                      survey.discrepancyPct != null) ...[
                    const Divider(height: 1, color: AppColors.divider),
                    _discrepancyReportRow(
                      diffMt: survey.discrepancyMt!,
                      pct: survey.discrepancyPct!,
                      isOverLimit: survey.isDiscrepancyOverLimit,
                    ),
                  ],
                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FAF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFB5EAD0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF08A65A),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Surveyor Authenticated • ${survey.surveyId}',
                            style: const TextStyle(
                              color: Color(0xFF1B4D36),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sharePdf(
    BuildContext context,
    WidgetRef ref,
    ActiveSurveyState survey,
  ) async {
    if (survey.validationError != null)
      throw StateError(survey.validationError!);
    if (survey.isSyncedToServer) {
      try {
        final bytes = await ref
            .read(apiClientProvider)
            .getBytes(
              '/api/v1/surveys/${Uri.encodeComponent(survey.surveyId)}/report.pdf',
            );
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                Uint8List.fromList(bytes),
                mimeType: 'application/pdf',
                name: 'survey-${survey.surveyId}.pdf',
              ),
            ],
          ),
        );
      } catch (error) {
        if (context.mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Server report unavailable. Retry: $error')),
          );
      }
      return;
    }
    final calc = survey.calculation;
    final document = pw.Document();
    const navy = PdfColor.fromInt(0xFF0F2747);
    const blue = PdfColor.fromInt(0xFF1D78C8);
    const ink = PdfColor.fromInt(0xFF102A43);
    const muted = PdfColor.fromInt(0xFF486581);
    const line = PdfColor.fromInt(0xFFD9E2EC);
    final fmt = NumberFormat('#,##0.000');
    final shortExcess = survey.discrepancyMt;
    final evidenceCount = survey.readings.values
        .where(
          (reading) => reading.imagePath != null || reading.videoPath != null,
        )
        .length;
    final videoCount = survey.readings.values
        .where((reading) => reading.videoPath != null)
        .length;

    pw.Widget sectionTitle(String title) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 7),
      child: pw.Text(
        title.toUpperCase(),
        style: pw.TextStyle(
          color: blue,
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
    pw.Widget keyValueTable(
      List<List<String>> rows,
    ) => pw.TableHelper.fromTextArray(
      border: pw.TableBorder.all(color: line, width: 0.6),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      cellStyle: const pw.TextStyle(color: ink, fontSize: 9),
      data: rows
          .map(
            (row) => [
              pw.Text(row[0], style: pw.TextStyle(color: muted, fontSize: 9)),
              row[1],
            ],
          )
          .toList(),
    );
    String value(double number) => fmt.format(number);
    String optional(double? number, {String suffix = ''}) =>
        number == null ? 'Not entered' : '${value(number)}$suffix';

    final evidencePhotos = <String, pw.MemoryImage>{};
    for (final entry in survey.readings.entries) {
      final imagePath = entry.value.imagePath;
      if (imagePath != null && await File(imagePath).exists())
        evidencePhotos[entry.key] = pw.MemoryImage(
          await File(imagePath).readAsBytes(),
        );
    }
    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          margin: const pw.EdgeInsets.fromLTRB(34, 34, 34, 38),
          theme: pw.ThemeData.withFont(),
        ),
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: navy, width: 3)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'VESSEL DRAFT SURVEY',
                    style: pw.TextStyle(
                      color: blue,
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'Draft Survey Report',
                    style: pw.TextStyle(
                      color: navy,
                      fontSize: 17,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.Text(
                survey.surveyId,
                style: const pw.TextStyle(color: muted, fontSize: 8),
              ),
            ],
          ),
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(color: muted, fontSize: 8),
          ),
        ),
        build: (context) => [
          sectionTitle('Survey particulars'),
          keyValueTable([
            ['Vessel', survey.ship.name],
            ['IMO', survey.ship.imo],
            ['Survey date', survey.formattedDate],
            ['Port', survey.port],
            ['Survey type', survey.surveyType],
            ['Alongside side', survey.alongsideSide],
            ['Density', '${survey.density.toStringAsFixed(4)} t/m3'],
            [
              'Status',
              survey.isSyncedToServer
                  ? 'Server synchronized; approval not asserted'
                  : 'Local draft / pending synchronization',
            ],
            ['Generated at (UTC)', DateTime.now().toUtc().toIso8601String()],
            ['LBP / LBM', '${survey.ship.lbpM} / ${survey.ship.lbmM} m'],
            ['Lightship', '${survey.ship.lightshipMt} MT'],
            [
              'Mark distances F/M/A',
              '${survey.ship.forwardMarkDistanceM} / ${survey.ship.midMarkDistanceM} / ${survey.ship.aftMarkDistanceM} m',
            ],
            ['Hydrostatic points used', '${survey.hydrostaticTable.length}'],
          ]),
          sectionTitle('Verified draft readings'),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: line, width: 0.6),
            headerDecoration: const pw.BoxDecoration(color: navy),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(color: ink, fontSize: 9),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            headers: const ['Station', 'Draft (m)', 'Source'],
            data: [
              [
                'FP',
                value(survey.fp),
                survey.readings.containsKey('FP') ? 'Verified' : 'Missing',
              ],
              [
                'FS',
                value(survey.fs),
                survey.readings.containsKey('FS') ? 'Verified' : 'Missing',
              ],
              [
                'MP',
                value(survey.mp),
                survey.readings.containsKey('MP') ? 'Verified' : 'Missing',
              ],
              [
                'MS',
                value(survey.ms),
                survey.readings.containsKey('MS') ? 'Verified' : 'Missing',
              ],
              [
                'AP',
                value(survey.ap),
                survey.readings.containsKey('AP') ? 'Verified' : 'Missing',
              ],
              [
                'AS',
                value(survey.asDraft),
                survey.readings.containsKey('AS') ? 'Verified' : 'Missing',
              ],
            ],
          ),
          sectionTitle('Hydrostatic calculation'),
          keyValueTable([
            ['Mean forward', '${value(calc.meanForward)} m'],
            ['Mean midship', '${value(calc.meanMid)} m'],
            ['Mean aft', '${value(calc.meanAft)} m'],
            ['Quarter mean draft', '${value(calc.quarterMeanDraft)} m'],
            ['Apparent trim', '${value(calc.apparentTrim)} m'],
            ['Real trim', '${value(calc.realTrim)} m'],
            ['Hull deflection', calc.hogSag],
            ['Sea-water displacement', '${value(calc.swDisplacement)} MT'],
            ['LCF', '${value(calc.lcf)} m'],
            ['TPC', '${value(calc.tpc)} MT/cm'],
            ['MCTC +0.50 m', '${value(calc.mctcPlus50)} MT-m'],
            ['MCTC -0.50 m', '${value(calc.mctcMinus50)} MT-m'],
            ['First trim correction', '${value(calc.firstTrimCorrection)} MT'],
            [
              'Second trim correction',
              '${value(calc.secondTrimCorrection)} MT',
            ],
            ['Density correction', '${value(calc.densityCorrection)} MT'],
            ['Final displacement', '${value(calc.finalDisplacement)} MT'],
            ['Total deductables', '${value(calc.totalDeductables)} MT'],
            ['Net displacement', '${value(calc.netDisplacement)} MT'],
            ['Calculation version', 'federal-dart-v2'],
          ]),
          sectionTitle('Cargo reconciliation'),
          keyValueTable([
            ['B/L cargo', optional(survey.blCargoMt, suffix: ' MT')],
            ['Draft survey cargo', '${value(survey.draftSurveyCargoMt)} MT'],
            [
              'Shore scale cargo',
              optional(survey.shoreScaleCargoMt, suffix: ' MT'),
            ],
            [
              'Short/Excess (Draft survey - B/L)',
              shortExcess == null ? 'Not entered' : '${value(shortExcess)} MT',
            ],
          ]),
          keyValueTable([
            [
              'Shore discrepancy (Shore - Draft)',
              optional(survey.shoreDiscrepancyMt, suffix: ' MT'),
            ],
          ]),
          sectionTitle('Evidence and QA'),
          keyValueTable([
            [
              'Captured station evidence',
              '$evidenceCount of ${survey.readings.length}',
            ],
            ['Short video evidence', '$videoCount station video(s)'],
            [
              'OCR workflow',
              '16 seconds, 2-second samples, stable mean verification',
            ],
            [
              'Manual edits',
              '${survey.readings.values.where((reading) => reading.isManualOverride).length}',
            ],
          ]),
          ...survey.readings.entries.map(
            (entry) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${entry.key}: ${entry.value.reading.toStringAsFixed(3)} m | ${entry.value.capturedAt.toUtc().toIso8601String()} | ${entry.value.isManualOverride ? 'Surveyor corrected' : 'Surveyor accepted'}',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.Text(
                  'OCR confidence: ${entry.value.confidence > 0 ? '${entry.value.confidence}%' : 'uncalibrated'}; Raw OCR: ${entry.value.rawOcrText ?? 'not recorded'}',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                if (evidencePhotos.containsKey(entry.key))
                  pw.Image(
                    evidencePhotos[entry.key]!,
                    height: 130,
                    fit: pw.BoxFit.contain,
                  ),
              ],
            ),
          ),
          if (survey.remarks.trim().isNotEmpty) ...[
            sectionTitle('Remarks'),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(9),
              decoration: pw.BoxDecoration(
                color: const PdfColor.fromInt(0xFFF8FAFC),
                border: pw.Border.all(color: line),
              ),
              child: pw.Text(
                survey.remarks.trim(),
                style: const pw.TextStyle(color: ink, fontSize: 9),
              ),
            ),
          ],
          pw.SizedBox(height: 24),
          pw.Row(
            children: [
              pw.Expanded(child: pw.Divider(color: muted)),
              pw.SizedBox(width: 18),
              pw.Expanded(child: pw.Divider(color: muted)),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Surveyor verification',
                style: pw.TextStyle(color: muted, fontSize: 8),
              ),
              pw.Text(
                'Administrator review',
                style: pw.TextStyle(color: muted, fontSize: 8),
              ),
            ],
          ),
        ],
      ),
    );
    try {
      final bytes = await document.save();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              name: '${survey.surveyId}.pdf',
              mimeType: 'application/pdf',
            ),
          ],
          text: 'Draft survey report for ${survey.ship.name}',
        ),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share report: $error')),
        );
      }
    }
  }

  Widget _tableDataRow({
    required String leftCode,
    required String leftDraft,
    bool leftIsAuto = false,
    required String rightCode,
    required String rightDraft,
    bool rightIsAuto = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  leftCode,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (leftIsAuto) ...[const SizedBox(width: 6), _autoBadge()],
                const Spacer(),
                Text(
                  leftDraft,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(width: 1, height: 20, color: const Color(0xFFE2EAF2)),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Text(
                  rightCode,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (rightIsAuto) ...[const SizedBox(width: 6), _autoBadge()],
                const Spacer(),
                Text(
                  rightDraft,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _autoBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFFFF7),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFB5EAD0)),
      ),
      child: const Text(
        'Auto',
        style: TextStyle(
          color: Color(0xFF08A65A),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _hydroRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _discrepancyReportRow({
    required double diffMt,
    required double pct,
    required bool isOverLimit,
  }) {
    final sign = diffMt >= 0 ? '+' : '';
    final formatted =
        '$sign${diffMt.toStringAsFixed(0)} MT ($sign${pct.toStringAsFixed(2)}%)';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Discrepancy (B/L vs Draft)',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isOverLimit
                  ? const Color(0xFFFEE2E2)
                  : const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isOverLimit
                    ? const Color(0xFFFECACA)
                    : const Color(0xFFBBF7D0),
              ),
            ),
            child: Text(
              formatted,
              style: TextStyle(
                color: isOverLimit
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF15803D),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
