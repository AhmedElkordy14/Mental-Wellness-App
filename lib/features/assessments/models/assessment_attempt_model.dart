class AssessmentAttemptModel {
  const AssessmentAttemptModel({
    this.id,
    required this.userId,
    required this.assessmentId,
    required this.assessmentVersion,
    required this.assessmentTitle,
    required this.status,
    required this.currentQuestionIndex,
    required this.totalQuestions,
    required this.scorableQuestions,
    this.matchedAnswers,
    this.matchPercentage,
    this.scoringVersion = 1,
    required this.startedAt,
    required this.updatedAt,
    this.completedAt,
  });

  // يكون null قبل حفظ المحاولة لأول مرة
  final int? id;

  final int userId;

  final String assessmentId;
  final int assessmentVersion;
  final String assessmentTitle;

  // in_progress أو completed
  final String status;

  // يبدأ من صفر
  final int currentQuestionIndex;

  final int totalQuestions;
  final int scorableQuestions;

  // تبقى null إلى أن تكتمل المحاولة
  final int? matchedAnswers;
  final double? matchPercentage;

  final int scoringVersion;

  final DateTime startedAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  bool get isCompleted => status == 'completed';

  bool get isInProgress => status == 'in_progress';

  // تحويل سجل SQLite إلى كائن Dart
  factory AssessmentAttemptModel.fromMap(Map<String, Object?> map) {
    final completedAtValue = map['completed_at'] as String?;

    return AssessmentAttemptModel(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      assessmentId: map['assessment_id'] as String,
      assessmentVersion: map['assessment_version'] as int,
      assessmentTitle: map['assessment_title'] as String,
      status: map['status'] as String,
      currentQuestionIndex: map['current_question_index'] as int,
      totalQuestions: map['total_questions'] as int,
      scorableQuestions: map['scorable_questions'] as int,
      matchedAnswers: map['matched_answers'] as int?,
      matchPercentage: (map['match_percentage'] as num?)?.toDouble(),
      scoringVersion: map['scoring_version'] as int,
      startedAt: DateTime.parse(map['started_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      completedAt: completedAtValue == null
          ? null
          : DateTime.parse(completedAtValue),
    );
  }

  // تحويل الكائن إلى بيانات قابلة للحفظ في SQLite
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'assessment_id': assessmentId,
      'assessment_version': assessmentVersion,
      'assessment_title': assessmentTitle,
      'status': status,
      'current_question_index': currentQuestionIndex,
      'total_questions': totalQuestions,
      'scorable_questions': scorableQuestions,
      'matched_answers': matchedAnswers,
      'match_percentage': matchPercentage,
      'scoring_version': scoringVersion,
      'started_at': startedAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'completed_at': completedAt?.toUtc().toIso8601String(),
    };
  }
}
