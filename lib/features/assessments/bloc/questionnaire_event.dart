abstract class QuestionnaireEvent {
  const QuestionnaireEvent();
}

// اختيار إجابة للسؤال.
class AnswerSelected extends QuestionnaireEvent {
  const AnswerSelected({required this.questionId, required this.answer});

  final String questionId;
  final String answer;
}

// الانتقال للسؤال التالي.
class NextRequested extends QuestionnaireEvent {
  const NextRequested();
}

// العودة للسؤال السابق.
class PreviousRequested extends QuestionnaireEvent {
  const PreviousRequested();
}

// إنهاء الفحص وحفظ النتيجة.
class SubmitRequested extends QuestionnaireEvent {
  const SubmitRequested();
}
