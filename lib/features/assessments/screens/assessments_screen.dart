import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/app_button.dart';
import '../bloc/assessment_list_bloc.dart';
import '../bloc/assessment_list_event.dart';
import '../bloc/assessment_list_state.dart';
import '../repositories/assessment_repository.dart';
import '../widgets/assessment_tile.dart';
import 'question_screen.dart';

class AssessmentsScreen extends StatelessWidget {
  const AssessmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AssessmentListBloc(assessmentRepository: AssessmentRepository())
            ..add(const AssessmentListRequested()),
      child: const AssessmentsView(),
    );
  }
}

class AssessmentsView extends StatelessWidget {
  const AssessmentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Choose an assessment')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'What would you like to check today?',
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),

                  // البحث ضمن الفحوصات.
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search assessments...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      context.read<AssessmentListBloc>().add(
                        AssessmentSearchChanged(value),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  Expanded(
                    child: BlocBuilder<AssessmentListBloc, AssessmentListState>(
                      builder: (context, state) {
                        if (state is AssessmentListInitial ||
                            state is AssessmentListLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (state is AssessmentListFailure) {
                          return Center(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    state.message,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: 20),
                                  AppButton(
                                    text: 'Try again',
                                    onPressed: () {
                                      context.read<AssessmentListBloc>().add(
                                        const AssessmentListRequested(),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        if (state is AssessmentListLoaded) {
                          if (state.assessments.isEmpty) {
                            return const Center(
                              child: Text(
                                'No assessments found.',
                                textAlign: TextAlign.center,
                              ),
                            );
                          }

                          return ListView.separated(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: state.assessments.length,
                            separatorBuilder: (context, index) {
                              return const Divider(height: 1);
                            },
                            itemBuilder: (context, index) {
                              final assessment = state.assessments[index];

                              return AssessmentTile(
                                assessment: assessment,
                                onTap: () {
                                  FocusScope.of(context).unfocus();

                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => QuestionScreen(
                                        assessment: assessment,
                                      ),
                                    ),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
