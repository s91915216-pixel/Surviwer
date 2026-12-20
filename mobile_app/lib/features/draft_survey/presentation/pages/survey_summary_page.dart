import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class SurveySummaryPage extends ConsumerWidget {
  const SurveySummaryPage({super.key});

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
          'Survey Summary',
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
          color: AppColors.background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120B2D4F),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 58,
                          height: 58,
                          child: Image.asset(
                            'assets/images/rinson-chory-2vPGGOU-wLA-unsplash.jpg',
                            fit: BoxFit.cover,
                            alignment: survey.ship.alignment,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              survey.ship.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'IMO: ${survey.ship.imo} • ${survey.surveyId}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  const SizedBox(height: 6),

                  _summaryRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Date',
                    value: survey.formattedDate,
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  _summaryRow(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: survey.port,
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  _summaryRow(
                    icon: Icons.straighten_rounded,
                    label: 'Mean Draft',
                    value: '${calc.quarterMeanDraft.toStringAsFixed(2)} m',
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  _summaryRow(
                    icon: Icons.scale_outlined,
                    label: 'Displacement',
                    value:
                        '${numFmt.format(calc.finalDisplacement.round())} MT',
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  _summaryRow(
                    icon: Icons.receipt_long_outlined,
                    label: 'Cargo Uplift (B/L)',
                    value: blText,
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  _summaryRow(
                    icon: Icons.inventory_2_outlined,
                    label: 'Cargo (Draft Survey)',
                    value: draftCargoText,
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  _summaryRow(
                    icon: Icons.monitor_weight_outlined,
                    label: 'Shore Scale Figure',
                    value: shoreText,
                  ),
                  _summaryRow(
                    icon: Icons.compare_arrows,
                    label: 'B/L excess (+) / short (-): Draft - B/L',
                    value: survey.discrepancyMt == null
                        ? 'Not entered'
                        : '${survey.discrepancyMt!.toStringAsFixed(3)} MT',
                  ),
                  _summaryRow(
                    icon: Icons.compare_arrows,
                    label: 'Shore discrepancy: Shore - Draft',
                    value: survey.shoreDiscrepancyMt == null
                        ? 'Not entered'
                        : '${survey.shoreDiscrepancyMt!.toStringAsFixed(3)} MT',
                  ),
                  if (survey.discrepancyMt != null &&
                      survey.discrepancyPct != null) ...[
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.divider,
                    ),
                    _discrepancyRow(
                      diffMt: survey.discrepancyMt!,
                      pct: survey.discrepancyPct!,
                      isOverLimit: survey.isDiscrepancyOverLimit,
                    ),
                  ],
                  const SizedBox(height: 22),

                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: AsyncOutlinedButton.icon(
                      onPressed: () {
                        context.pushNamed(RouteNames.surveyReport);
                      },
                      icon: const Icon(Icons.description_outlined, size: 22),
                      label: const Text(
                        'Preview Report',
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
                  const SizedBox(height: 12),

                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: AsyncFilledButton(
                      onPressed: survey.isSubmitting
                          ? null
                          : () async {
                              try {
                                await ref
                                    .read(activeSurveyProvider.notifier)
                                    .submitSurvey();
                              } catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(error.toString())),
                                  );
                                  return;
                                }
                              }
                              if (context.mounted) {
                                context.pushNamed(RouteNames.surveySuccess);
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.referenceActionBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: survey.isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Submit Survey',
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
      ),
    );
  }

  Widget _summaryRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.referenceIconBlue, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _discrepancyRow({
    required double diffMt,
    required double pct,
    required bool isOverLimit,
  }) {
    final sign = diffMt >= 0 ? '+' : '';
    final formatted =
        '$sign${diffMt.toStringAsFixed(0)} MT ($sign${pct.toStringAsFixed(2)}%)';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(
            Icons.compare_arrows_rounded,
            color: isOverLimit
                ? const Color(0xFFDC2626)
                : AppColors.referenceIconBlue,
            size: 20,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Discrepancy (B/L vs Draft)',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isOverLimit
                    ? const Color(0xFFFEE2E2)
                    : const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                formatted,
                style: TextStyle(
                  color: isOverLimit
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF15803D),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
