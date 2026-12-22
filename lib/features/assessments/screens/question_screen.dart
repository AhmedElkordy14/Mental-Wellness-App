import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../bloc/questionnaire_bloc.dart';
import '../bloc/questionnaire_event.dart';
import '../bloc/questionnaire_state.dart';
import '../models/assessment_model.dart';
import '../repositories/attempt_repository.dart';
import '../widgets/answer_option.dart';
import 'result_screen.dart';

class QuestionScreen extends StatelessWidget {
  const QuestionScreen({super.key, required this.assessment});

  final AssessmentModel assessment;

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;

    if (authState is! AuthAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Assessment')),
        body: const Center(
          child: Text('Please log in to start an assessment.'),
        ),
      );
    }

    if (assessment.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(assessment.title)),
        body: const Center(
          child: Text('No questions are available for this assessment.'),
        ),
      );
    }

    return BlocProvider(
      create: (context) => QuestionnaireBloc(
        assessment: assessment,
        attemptRepository: AttemptRepository(database: AppDatabase.instance),
        userId: authState.user.id,
      ),
      child: const QuestionnaireView(),
    );
  }
}

class QuestionnaireView extends StatefulWidget {
  const QuestionnaireView({super.key});

  @override
  State<QuestionnaireView> createState() => _QuestionnaireViewState();
}

class _QuestionnaireViewState extends State<QuestionnaireView> {
  bool _allowPop = false;
  bool _exitDialogOpen = false;

  Future<void> _confirmExit() async {
    if (_exitDialogOpen || _allowPop) {
      return;
    }

    final bloc = context.read<QuestionnaireBloc>();

    if (bloc.state.isSaving || bloc.state.isCompleted) {
      return;
    }

    _exitDialogOpen = true;

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Leave assessment?'),
          content: const Text(
            'Your answers have not been saved. '
            'Leaving now will discard your progress.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Continue assessment'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Leave'),
            ),
          ],
        );
      },
    );

    _exitDialogOpen = false;

    if (!mounted || shouldExit != true) {
      return;
    }

    setState(() {
      _allowPop = true;
    });

    // الانتظار حتى يتحدث PopScope قبل إغلاق الصفحة.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<QuestionnaireBloc, QuestionnaireState>(
      listener: (context, state) {
        final errorMessage = state.errorMessage;

        if (errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(errorMessage)));
        }

        final attempt = state.savedAttempt;

        // عرض النتيجة فقط بعد نجاح الحفظ في SQLite.
        if (state.isCompleted && attempt != null) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => ResultScreen(
                assessmentTitle: attempt.assessmentTitle,
                percentage: attempt.matchPercentage!,
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final question = state.currentQuestion;
        final canInteract = !state.isSaving && !state.isCompleted;

        return PopScope(
          canPop: _allowPop,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _confirmExit();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(state.assessment.title),
              leading: IconButton(
                tooltip: 'Back',
                onPressed: canInteract ? _confirmExit : null,
                icon: const Icon(Icons.arrow_back),
              ),
            ),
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
                          'Question ${state.currentIndex + 1} '
                          'of ${state.totalQuestions}',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: state.progress,
                            minHeight: 10,
                            backgroundColor: AppColors.border,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          '${state.answeredCount} '
                          'of ${state.totalQuestions} answered',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: 40),

                        Text(question.text, style: textTheme.headlineSmall),
                        const SizedBox(height: 28),

                        AnswerOption(
                          label: 'Yes',
                          isSelected: state.selectedAnswer == 'Y',
                          enabled: canInteract,
                          onTap: () {
                            context.read<QuestionnaireBloc>().add(
                              AnswerSelected(
                                questionId: question.id,
                                answer: 'Y',
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),

                        AnswerOption(
                          label: 'No',
                          isSelected: state.selectedAnswer == 'N',
                          enabled: canInteract,
                          onTap: () {
                            context.read<QuestionnaireBloc>().add(
                              AnswerSelected(
                                questionId: question.id,
                                answer: 'N',
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 40),

                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                text: 'Previous',
                                isOutlined: true,
                                onPressed: canInteract && !state.isFirstQuestion
                                    ? () {
                                        context.read<QuestionnaireBloc>().add(
                                          const PreviousRequested(),
                                        );
                                      }
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppButton(
                                text: state.isLastQuestion ? 'Finish' : 'Next',
                                isLoading: state.isSaving,
                                onPressed: state.isLastQuestion
                                    ? (state.canSubmit
                                          ? () {
                                              context
                                                  .read<QuestionnaireBloc>()
                                                  .add(const SubmitRequested());
                                            }
                                          : null)
                                    : (state.canGoNext
                                          ? () {
                                              context
                                                  .read<QuestionnaireBloc>()
                                                  .add(const NextRequested());
                                            }
                                          : null),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        TextButton(
                          onPressed: canInteract ? _confirmExit : null,
                          child: const Text('Exit assessment'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
