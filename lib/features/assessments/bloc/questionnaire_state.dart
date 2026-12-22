import '../models/assessment_attempt_model.dart';
import '../models/assessment_model.dart';
import '../models/question_model.dart';

class QuestionnaireState {
  QuestionnaireState({
    required this.assessment,
    this.currentIndex = 0,
    Map<String, String> answers = const {},
    this.isCompleted = false,
    this.isSaving = false,
    this.errorMessage,
    this.savedAttempt,
  }) : answers = Map<String, String>.unmodifiable(answers);

  final AssessmentModel assessment;
  final int currentIndex;
  final Map<String, String> answers;

  final bool isCompleted;
  final bool isSaving;
  final String? errorMessage;
  final AssessmentAttemptModel? savedAttempt;

  QuestionModel get currentQuestion {
    return assessment.questions[currentIndex];
  }

  String? get selectedAnswer => answers[currentQuestion.id];

  int get totalQuestions => assessment.questions.length;

  int get answeredCount {
    return assessment.questions.where((question) {
      final answer = answers[question.id];
      return answer == 'Y' || answer == 'N';
    }).length;
  }

  bool get isFirstQuestion => currentIndex == 0;

  bool get isLastQuestion => currentIndex == totalQuestions - 1;

  bool get canGoNext {
    return !isSaving &&
        !isCompleted &&
        selectedAnswer != null &&
        !isLastQuestion;
  }

  bool get canSubmit {
    return !isSaving &&
        !isCompleted &&
        isLastQuestion &&
        answeredCount == totalQuestions;
  }

  double get progress => answeredCount / totalQuestions;

  QuestionnaireState copyWith({
    int? currentIndex,
    Map<String, String>? answers,
    bool? isCompleted,
    bool? isSaving,
    String? errorMessage,
    AssessmentAttemptModel? savedAttempt,
  }) {
    return QuestionnaireState(
      assessment: assessment,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      isCompleted: isCompleted ?? this.isCompleted,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      savedAttempt: savedAttempt ?? this.savedAttempt,
    );
  }
}
