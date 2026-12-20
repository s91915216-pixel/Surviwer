import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class CalculationResultPage extends ConsumerWidget {
  const CalculationResultPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final survey = ref.watch(activeSurveyProvider);
    final calc = survey.calculation;
    final numFmt = NumberFormat('#,##0');

    final rows = [
      (
        label: 'Quarter Mean Draft',
        value: calc.quarterMeanDraft.toStringAsFixed(2),
        unit: 'm',
      ),
      (
        label: 'Real Trim (A/F)',
        value: calc.realTrim.abs().toStringAsFixed(2),
        unit: calc.realTrim >= 0 ? 'm (Aft)' : 'm (Fwd)',
      ),
      (
        label: 'Final Displacement',
        value: numFmt.format(calc.finalDisplacement.round()),
        unit: 'MT',
      ),
      (
        label: 'Cargo (Draft Survey)',
        value: numFmt.format(survey.draftSurveyCargoMt.round()),
        unit: 'MT',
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
          'Calculation Result',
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
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: List.generate(rows.length, (index) {
                      final item = rows[index];
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 18,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item.label,
                                  style: const TextStyle(
                                    color: Color(0xFF2C435A),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    text: item.value,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: ' ${item.unit}',
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (index < rows.length - 1)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.divider,
                            ),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: AsyncOutlinedButton.icon(
                    onPressed: () => _showCalculationSheet(context, survey),
                    icon: const Icon(Icons.description_outlined, size: 22),
                    label: const Text(
                      'View Calculation Sheet',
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
                    onPressed: () {
                      context.pushNamed(RouteNames.surveySummary);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.referenceActionBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View Survey Summary',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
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

  void _showCalculationSheet(BuildContext context, ActiveSurveyState survey) {
    final calc = survey.calculation;
    final numFmt = NumberFormat('#,##0.0');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Hydrostatic Calculation Sheet • ${survey.ship.name}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(height: 24),
              _sheetRow(
                'SW Displacement',
                '${numFmt.format(calc.swDisplacement)} MT',
              ),
              _sheetRow(
                '1st Trim Correction',
                '${calc.firstTrimCorrection.toStringAsFixed(2)} MT',
              ),
              _sheetRow(
                '2nd Trim Correction',
                '${calc.secondTrimCorrection.toStringAsFixed(2)} MT',
              ),
              _sheetRow(
                'Density Correction (${survey.density.toStringAsFixed(3)})',
                '${calc.densityCorrection.toStringAsFixed(2)} MT',
              ),
              _sheetRow(
                'TPC / LCF',
                '${calc.tpc.toStringAsFixed(2)} / ${calc.lcf.toStringAsFixed(2)} m',
              ),
              _sheetRow(
                'Final Displacement',
                '${numFmt.format(calc.finalDisplacement)} MT',
              ),
              _sheetRow(
                'Net Cargo (Draft Survey)',
                '${numFmt.format(survey.draftSurveyCargoMt)} MT',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: AsyncFilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
