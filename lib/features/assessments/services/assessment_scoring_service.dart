import '../models/assessment_model.dart';

class AssessmentScoringService {
  double calculatePercentage({
    required AssessmentModel assessment,
    required Map<String, String> answers,
  }) {
    // منع حساب النتيجة قبل إكمال جميع الأسئلة
    for (final question in assessment.questions) {
      final answer = answers[question.id];

      if (answer != 'Y' && answer != 'N') {
        throw StateError('All questions must be answered before scoring.');
      }
    }

    // الأسئلة التي تدخل بالحساب فقط
    final scorableQuestions = assessment.questions
        .where((question) => question.isScorable)
        .toList();

    if (scorableQuestions.isEmpty) {
      throw StateError('This assessment has no scorable questions.');
    }

    var matchedAnswers = 0;

    for (final question in scorableQuestions) {
      if (answers[question.id] == question.conditionAnswer) {
        matchedAnswers++;
      }
    }

    return (matchedAnswers / scorableQuestions.length) * 100;
  }
}
