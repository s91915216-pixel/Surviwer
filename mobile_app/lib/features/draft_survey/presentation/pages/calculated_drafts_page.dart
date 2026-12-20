import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class CalculatedDraftsPage extends ConsumerWidget {
  const CalculatedDraftsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final survey = ref.watch(activeSurveyProvider);
    if (!survey.hasRequiredReadings) {
      return Scaffold(
        backgroundColor: AppColors.primaryNavy,
        appBar: AppBar(
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: Colors.white,
          title: const Text('Calculated Drafts'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 48,
                  color: Colors.amber,
                ),
                const SizedBox(height: 12),
                Text(
                  'Capture all required stations first: ${survey.requiredStationCodes.join(', ')}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                AsyncFilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Capture'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final calc = survey.calculation;

    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'Calculated Drafts',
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mean & Corrected Drafts',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _card([
                  _row(
                    'Mean Forward (FM)',
                    '${calc.meanForward.toStringAsFixed(3)} m',
                  ),
                  _row('Mean Mid (MM)', '${calc.meanMid.toStringAsFixed(3)} m'),
                  _row('Mean Aft (AM)', '${calc.meanAft.toStringAsFixed(3)} m'),
                  _row(
                    'Apparent Trim',
                    '${calc.apparentTrim.toStringAsFixed(3)} m',
                  ),
                ]),
                const SizedBox(height: 16),
                const Text(
                  'Stem / Stern Corrected Drafts',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _card([
                  _row(
                    'Corrected Forward',
                    '${calc.correctedForward.toStringAsFixed(3)} m',
                  ),
                  _row(
                    'Corrected Mid',
                    '${calc.correctedMid.toStringAsFixed(3)} m',
                  ),
                  _row(
                    'Corrected Aft',
                    '${calc.correctedAft.toStringAsFixed(3)} m',
                  ),
                  _row(
                    'Quarter Mean Draft',
                    '${calc.quarterMeanDraft.toStringAsFixed(3)} m',
                  ),
                  _row('Hull Deflection', calc.hogSag),
                ]),
                const SizedBox(height: 22),
                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: AsyncFilledButton(
                    onPressed: () {
                      context.pushNamed(RouteNames.calculationResult);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.referenceActionBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Compute Displacement',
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

  Widget _card(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(children.length, (i) {
          return Column(
            children: [
              children[i],
              if (i < children.length - 1)
                const Divider(height: 1, color: AppColors.divider),
            ],
          );
        }),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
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
}
