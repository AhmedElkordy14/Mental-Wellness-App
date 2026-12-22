import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/assessment_model.dart';
import '../repositories/attempt_repository.dart';
import 'questionnaire_event.dart';
import 'questionnaire_state.dart';

class QuestionnaireBloc extends Bloc<QuestionnaireEvent, QuestionnaireState> {
  QuestionnaireBloc({
    required AssessmentModel assessment,
    required AttemptRepository attemptRepository,
    required int userId,
  }) : _attemptRepository = attemptRepository,
       _userId = userId,
       super(QuestionnaireState(assessment: assessment)) {
    if (assessment.questions.isEmpty) {
      throw ArgumentError('The assessment must contain at least one question.');
    }

    final questionIds = assessment.questions
        .map((question) => question.id)
        .toSet();

    if (questionIds.length != assessment.questions.length) {
      throw ArgumentError('Question IDs must be unique within an assessment.');
    }

    on<AnswerSelected>(_onAnswerSelected);
    on<NextRequested>(_onNextRequested);
    on<PreviousRequested>(_onPreviousRequested);
    on<SubmitRequested>(_onSubmitRequested);
  }

  final AttemptRepository _attemptRepository;
  final int _userId;

  // حفظ الإجابة مؤقتًا ضمن حالة الفحص.
  void _onAnswerSelected(
    AnswerSelected event,
    Emitter<QuestionnaireState> emit,
  ) {
    if (state.isSaving || state.isCompleted) {
      return;
    }

    // قبول إجابة السؤال المعروض فقط.
    if (event.questionId != state.currentQuestion.id) {
      return;
    }

    if (event.answer != 'Y' && event.answer != 'N') {
      return;
    }

    final updatedAnswers = Map<String, String>.from(state.answers);

    updatedAnswers[event.questionId] = event.answer;

    emit(state.copyWith(answers: updatedAnswers, errorMessage: null));
  }

  // الانتقال للسؤال التالي بعد الإجابة.
  void _onNextRequested(NextRequested event, Emitter<QuestionnaireState> emit) {
    if (!state.canGoNext) {
      return;
    }

    emit(
      state.copyWith(currentIndex: state.currentIndex + 1, errorMessage: null),
    );
  }

  // العودة للسؤال السابق مع الاحتفاظ بالإجابات.
  void _onPreviousRequested(
    PreviousRequested event,
    Emitter<QuestionnaireState> emit,
  ) {
    if (state.isSaving || state.isCompleted || state.isFirstQuestion) {
      return;
    }

    emit(
      state.copyWith(currentIndex: state.currentIndex - 1, errorMessage: null),
    );
  }

  // حساب النتيجة وحفظ الفحص وإجاباته في SQLite.
  Future<void> _onSubmitRequested(
    SubmitRequested event,
    Emitter<QuestionnaireState> emit,
  ) async {
    if (state.isSaving || state.isCompleted || !state.canSubmit) {
      return;
    }

    emit(state.copyWith(isSaving: true, errorMessage: null));

    try {
      final attempt = await _attemptRepository.saveAttempt(
        userId: _userId,
        assessment: state.assessment,
        answers: state.answers,
        currentQuestionIndex: state.currentIndex,
        complete: true,
      );

      emit(
        state.copyWith(
          isSaving: false,
          isCompleted: true,
          savedAttempt: attempt,
          errorMessage: null,
        ),
      );
    } catch (_) {
      // إبقاء الإجابات ليتمكن المستخدم من إعادة محاولة الحفظ.
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: 'Unable to save your result. Please try again.',
        ),
      );
    }
  }
}
