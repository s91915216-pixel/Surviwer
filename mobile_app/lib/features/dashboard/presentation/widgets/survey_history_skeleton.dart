import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Card-shaped placeholders while the first history batch is loading.
class SurveyHistorySkeleton extends StatefulWidget {
  const SurveyHistorySkeleton({super.key});

  @override
  State<SurveyHistorySkeleton> createState() => _SurveyHistorySkeletonState();
}

class _SurveyHistorySkeletonState extends State<SurveyHistorySkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    lowerBound: .4,
    upperBound: 1,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return Semantics(
      label: 'Loading surveys',
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: FadeTransition(
                  opacity: _pulse,
                  child: Row(
                    children: [
                      bar(44, 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            bar(double.infinity, 16),
                            const SizedBox(height: 8),
                            bar(90, 10),
                            const SizedBox(height: 8),
                            bar(140, 10),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      bar(48, 22),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
