import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.assessmentTitle,
    required this.percentage,
  });

  final String assessmentTitle;
  final double percentage;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Assessment result')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Your assessment result',
                    style: textTheme.headlineMedium,
                  ),

                  const SizedBox(height: 12),

                  Text(assessmentTitle, style: textTheme.titleLarge),

                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.assignment_outlined,
                          size: 42,
                          color: AppColors.primary,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: textTheme.headlineLarge,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Answer pattern match',
                          style: textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'This percentage shows how many scored '
                          'answers match the reference pattern.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'This is not a diagnosis or a probability '
                    'of having a condition. A low percentage '
                    'does not rule out a condition.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'This result has not been saved.',
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),

                  AppButton(
                    text: 'Back to assessments',
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
