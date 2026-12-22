import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../assessments/repositories/attempt_repository.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_event.dart';
import '../bloc/history_state.dart';
import '../widgets/history_result_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthAuthenticated) {
          return Scaffold(
            appBar: AppBar(title: const Text('Assessment history')),
            body: const Center(
              child: Text('Please log in to view your history.'),
            ),
          );
        }

        return BlocProvider(
          key: ValueKey(authState.user.id),
          create: (context) => HistoryBloc(
            attemptRepository: AttemptRepository(
              database: AppDatabase.instance,
            ),
            userId: authState.user.id,
          )..add(const HistoryRequested()),
          child: const HistoryView(),
        );
      },
    );
  }
}

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  // مستويات تطابق الإجابات، وليست تصنيفات تشخيصية.
  AssessmentResultStatus _getResultStatus(double? percentage) {
    if (percentage == null ||
        !percentage.isFinite ||
        percentage < 0 ||
        percentage > 100) {
      return AssessmentResultStatus.unclassified;
    }

    if (percentage > 70) {
      return AssessmentResultStatus.highMatch;
    }

    if (percentage < 40) {
      return AssessmentResultStatus.lowMatch;
    }

    return AssessmentResultStatus.moderateMatch;
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final day = localDate.day.toString().padLeft(2, '0');
    final month = months[localDate.month - 1];
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day $month ${localDate.year} · $hour:$minute';
  }

  void _loadHistory(BuildContext context) {
    context.read<HistoryBloc>().add(const HistoryRequested());
  }

  void _showResult(
    BuildContext context, {
    required String title,
    required String date,
    required double? percentage,
  }) {
    final status = _getResultStatus(percentage);

    final Color backgroundColor;
    final Color foregroundColor;
    final IconData icon;
    final String label;

    switch (status) {
      case AssessmentResultStatus.highMatch:
        backgroundColor = const Color(0xFFFDE9E7);
        foregroundColor = const Color(0xFFAA2925);
        icon = Icons.priority_high_rounded;
        label = 'High answer pattern match';
        break;

      case AssessmentResultStatus.lowMatch:
        backgroundColor = const Color(0xFFE2EFE0);
        foregroundColor = const Color(0xFF426A38);
        icon = Icons.check_rounded;
        label = 'Low answer pattern match';
        break;

      case AssessmentResultStatus.moderateMatch:
        backgroundColor = const Color(0xFFF1F2F3);
        foregroundColor = const Color(0xFF555D66);
        icon = Icons.info_outline_rounded;
        label = 'Moderate answer pattern match';
        break;

      case AssessmentResultStatus.unclassified:
        backgroundColor = const Color(0xFFF1F2F3);
        foregroundColor = const Color(0xFF555D66);
        icon = Icons.help_outline_rounded;
        label = 'Result unavailable';
        break;
    }

    final hasValidPercentage = status != AssessmentResultStatus.unclassified;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;

        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: textTheme.headlineSmall?.copyWith(
                    fontFamily: 'serif',
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                Text(
                  date,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      ExcludeSemantics(
                        child: CircleAvatar(
                          radius: 28,
                          backgroundColor: foregroundColor,
                          child: Icon(icon, size: 34, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        hasValidPercentage
                            ? '${percentage!.toStringAsFixed(1)}%'
                            : 'Unavailable',
                        style: textTheme.headlineLarge?.copyWith(
                          color: foregroundColor,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),

                      Text(
                        label,
                        style: textTheme.titleMedium?.copyWith(
                          color: foregroundColor,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'This percentage shows how many scored answers '
                  'match the reference pattern.',
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                Text(
                  'The colors represent answer-match levels only. '
                  'This is not a diagnosis or a probability of having '
                  'a condition. A low percentage does not rule out '
                  'a condition.',
                  style: textTheme.bodySmall?.copyWith(
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                AppButton(
                  text: 'Close',
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Assessment history'),
        automaticallyImplyLeading: false,
        actions: [
          BlocBuilder<HistoryBloc, HistoryState>(
            builder: (context, state) {
              return IconButton(
                tooltip: 'Refresh history',
                onPressed: state is HistoryLoading
                    ? null
                    : () => _loadHistory(context),
                icon: const Icon(Icons.refresh),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) {
                if (state is HistoryInitial || state is HistoryLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is HistoryFailure) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.message,
                          style: textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        AppButton(
                          text: 'Try again',
                          onPressed: () => _loadHistory(context),
                        ),
                      ],
                    ),
                  );
                }

                if (state is HistoryLoaded) {
                  if (state.isEmpty) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.history,
                            size: 64,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'No assessments yet',
                            style: textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Complete an assessment to see '
                            'your saved results here.',
                            style: textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: state.attempts.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 12);
                    },
                    itemBuilder: (context, index) {
                      final attempt = state.attempts[index];
                      final percentage = attempt.matchPercentage;
                      final completedAt = attempt.completedAt;

                      final date = completedAt == null
                          ? 'Date unavailable'
                          : _formatDate(completedAt);

                      return HistoryResultCard(
                        title: attempt.assessmentTitle,
                        date: date,
                        percentage: percentage,
                        status: _getResultStatus(percentage),
                        onTap: () {
                          _showResult(
                            context,
                            title: attempt.assessmentTitle,
                            date: date,
                            percentage: percentage,
                          );
                        },
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
  }
}
