import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/assessment_model.dart';

class AssessmentTile extends StatelessWidget {
  const AssessmentTile({
    super.key,
    required this.assessment,
    required this.onTap,
  });

  final AssessmentModel assessment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: const Icon(Icons.assignment_outlined, color: AppColors.purple),
      title: Text(assessment.title),
      subtitle: Text('${assessment.questionCount} questions'),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
