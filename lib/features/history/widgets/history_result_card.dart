import 'package:flutter/material.dart';

enum AssessmentResultStatus { highMatch, lowMatch, moderateMatch, unclassified }

class HistoryResultCard extends StatelessWidget {
  const HistoryResultCard({
    super.key,
    required this.title,
    required this.date,
    required this.percentage,
    required this.onTap,
    this.status = AssessmentResultStatus.unclassified,
  });

  final String title;
  final String date;
  final double? percentage;
  final VoidCallback onTap;
  final AssessmentResultStatus status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final score = percentage;

    final hasValidPercentage =
        score != null && score.isFinite && score >= 0 && score <= 100;

    final effectiveStatus = hasValidPercentage
        ? status
        : AssessmentResultStatus.unclassified;

    final Color backgroundColor;
    final Color foregroundColor;
    final Color borderColor;
    final IconData icon;
    final String label;

    switch (effectiveStatus) {
      case AssessmentResultStatus.highMatch:
        backgroundColor = const Color(0xFFFDE9E7);
        foregroundColor = const Color(0xFFAA2925);
        borderColor = const Color(0xFFF0C2BE);
        icon = Icons.priority_high_rounded;
        label = 'High answer pattern match';
        break;

      case AssessmentResultStatus.lowMatch:
        backgroundColor = const Color(0xFFE2EFE0);
        foregroundColor = const Color(0xFF426A38);
        borderColor = const Color(0xFFC2D8BC);
        icon = Icons.check_rounded;
        label = 'Low answer pattern match';
        break;

      case AssessmentResultStatus.moderateMatch:
        backgroundColor = const Color(0xFFF1F2F3);
        foregroundColor = const Color(0xFF555D66);
        borderColor = const Color(0xFFDCE0E3);
        icon = Icons.info_outline_rounded;
        label = 'Moderate answer pattern match';
        break;

      case AssessmentResultStatus.unclassified:
        backgroundColor = const Color(0xFFF1F2F3);
        foregroundColor = const Color(0xFF555D66);
        borderColor = const Color(0xFFDCE0E3);
        icon = Icons.help_outline_rounded;
        label = hasValidPercentage
            ? 'Result not interpreted'
            : 'Result unavailable';
        break;
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: backgroundColor,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الأيقونة تعبّر عن مستوى تطابق الإجابات.
              ExcludeSemantics(
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: foregroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontFamily: 'serif',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF17232B),
                      ),
                    ),
                    const SizedBox(height: 6),

                    Text(
                      date,
                      style: textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF555D66),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: foregroundColor,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),

                    if (hasValidPercentage) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${score!.toStringAsFixed(1)}% '
                        'answer pattern match',
                        style: textTheme.bodySmall?.copyWith(
                          color: foregroundColor,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),

              ExcludeSemantics(
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: foregroundColor,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
