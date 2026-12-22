import 'question_model.dart';

class AssessmentModel {
  AssessmentModel({
    required this.id,
    required this.version,
    required this.title,
    required List<QuestionModel> questions,
  }) : questions = List<QuestionModel>.unmodifiable(questions);

  final String id;
  final int version;
  final String title;
  final List<QuestionModel> questions;

  // العدد الكلي للأسئلة
  int get questionCount => questions.length;

  // عدد الأسئلة التي تدخل بالحساب
  int get scorableQuestionCount {
    return questions.where((question) => question.isScorable).length;
  }

  factory AssessmentModel.fromJson(Map<String, dynamic> json) {
    final questionsJson = json['questions'] as List<dynamic>;

    final questions = questionsJson.map((item) {
      return QuestionModel.fromJson(item as Map<String, dynamic>);
    }).toList();

    // ترتيب الأسئلة حسب ترتيبها بالملف
    questions.sort((first, second) => first.order.compareTo(second.order));

    return AssessmentModel(
      id: json['id'] as String,
      version: json['version'] as int,
      title: json['title'] as String,
      questions: questions,
    );
  }
}
