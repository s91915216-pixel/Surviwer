import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class DraftReadingsSummaryPage extends ConsumerWidget {
  const DraftReadingsSummaryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final survey = ref.watch(activeSurveyProvider);

    final items = [
      (
        code: 'FP',
        label: 'Forward - Port (FP)',
        val: survey.readingOrNull('FP'),
        rec: survey.readings['FP'],
      ),
      (
        code: 'FS',
        label: 'Forward - Starboard (FS)',
        val: survey.readingOrNull('FS'),
        rec: survey.readings['FS'],
      ),
      (
        code: 'AP',
        label: 'Aft - Port (AP)',
        val: survey.readingOrNull('AP'),
        rec: survey.readings['AP'],
      ),
      (
        code: 'AS',
        label: 'Aft - Starboard (AS)',
        val: survey.readingOrNull('AS'),
        rec: survey.readings['AS'],
      ),
      (
        code: 'MP',
        label: 'Mid - Port (MP)',
        val: survey.readingOrNull('MP'),
        rec: survey.readings['MP'],
      ),
      (
        code: 'MS',
        label: 'Mid - Starboard (MS)',
        val: survey.readingOrNull('MS'),
        rec: survey.readings['MS'],
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'Draft Readings Summary',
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
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: Column(
              children: [
                ...items.map((item) {
                  final rec = item.rec;
                  final statusText = rec == null
                      ? 'Missing'
                      : (rec.isManualOverride
                            ? 'Verified (Edited)'
                            : (rec.confidence == 0
                                  ? 'Verified • OCR confidence uncalibrated'
                                  : 'Verified • OCR (${rec.confidence}%)'));
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.label,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                statusText,
                                style: TextStyle(
                                  color: rec?.isManualOverride == true
                                      ? const Color(0xFFB45309)
                                      : const Color(0xFF15803D),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          item.val == null
                              ? '—'
                              : '${item.val!.toStringAsFixed(2)} m',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (survey.validationError != null)
                  Text(
                    survey.validationError!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: AsyncFilledButton(
                    onPressed: survey.validationError != null
                        ? null
                        : () {
                            context.pushNamed(RouteNames.calculatedDrafts);
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.referenceActionBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Calculate Drafts',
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
