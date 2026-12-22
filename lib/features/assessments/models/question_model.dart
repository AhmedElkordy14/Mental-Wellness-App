class QuestionModel {
  const QuestionModel({
    required this.id,
    required this.order,
    required this.text,
    required this.answerType,
    required this.conditionAnswer,
    required this.comparisonAnswer,
    required this.isScorable,
    this.exclusionReason,
  });

  final String id;
  final int order;
  final String text;
  final String answerType;

  // الإجابة المرجعية بكل عمود
  final String conditionAnswer;
  final String comparisonAnswer;

  // هل يدخل السؤال في حساب نسبة التطابق؟
  final bool isScorable;
  final String? exclusionReason;

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      order: json['order'] as int,
      text: json['text'] as String,
      answerType: json['answer_type'] as String,
      conditionAnswer: json['condition_answer'] as String,
      comparisonAnswer: json['comparison_answer'] as String,
      isScorable: json['is_scorable'] as bool,
      exclusionReason: json['exclusion_reason'] as String?,
    );
  }
}
