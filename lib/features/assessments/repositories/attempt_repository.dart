import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../models/assessment_attempt_model.dart';
import '../models/assessment_model.dart';

class AttemptRepository {
  AttemptRepository({required AppDatabase database}) : _database = database;

  final AppDatabase _database;

  // حفظ محاولة جديدة أو تحديث محاولة غير مكتملة.
  // عند complete = true نحسب النتيجة وننهي المحاولة.
  Future<AssessmentAttemptModel> saveAttempt({
    required int userId,
    required AssessmentModel assessment,
    required Map<String, String> answers,
    required int currentQuestionIndex,
    int? attemptId,
    bool complete = false,
  }) async {
    // نسخة ثابتة حتى لا تتغير الإجابات أثناء الحفظ
    final savedAnswers = Map<String, String>.from(answers);
    final questions = assessment.questions;

    if (questions.isEmpty) {
      throw StateError('The assessment has no questions.');
    }

    if (currentQuestionIndex < 0 || currentQuestionIndex >= questions.length) {
      throw ArgumentError('Invalid question index.');
    }

    final questionIds = questions.map((q) => q.id).toSet();

    if (questionIds.length != questions.length) {
      throw StateError('Duplicate question IDs.');
    }

    // التأكد أن كل إجابة تخص سؤالًا في هذا التقييم
    for (final entry in savedAnswers.entries) {
      if (!questionIds.contains(entry.key)) {
        throw ArgumentError('Unknown question: ${entry.key}');
      }

      if (entry.value != 'Y' && entry.value != 'N') {
        throw ArgumentError('Answers must be Y or N.');
      }
    }

    if (complete && savedAnswers.length != questions.length) {
      throw StateError('All questions must be answered.');
    }

    final scorableQuestions = questions
        .where((question) => question.isScorable)
        .toList();

    int? matchedAnswers;
    double? matchPercentage;

    if (complete) {
      if (scorableQuestions.isEmpty) {
        throw StateError('No scorable questions.');
      }

      matchedAnswers = scorableQuestions.where((question) {
        return savedAnswers[question.id] == question.conditionAnswer;
      }).length;

      matchPercentage = matchedAnswers / scorableQuestions.length * 100;
    }

    final db = await _database.database;

    // حفظ المحاولة والإجابات معًا.
    // إذا فشلت أي خطوة، تتراجع جميع تعديلات المعاملة.
    return db.transaction<AssessmentAttemptModel>((txn) async {
      final now = DateTime.now().toUtc();
      final nowText = now.toIso8601String();

      Map<String, Object?>? existingAttempt;

      if (attemptId != null) {
        existingAttempt = await _findOwnedAttempt(
          txn,
          attemptId: attemptId,
          userId: userId,
        );

        if (existingAttempt['status'] == 'completed') {
          throw StateError('Completed attempts cannot be edited.');
        }

        if (existingAttempt['assessment_id'] != assessment.id ||
            existingAttempt['assessment_version'] != assessment.version) {
          throw StateError('Assessment version does not match.');
        }

        if (existingAttempt['total_questions'] != questions.length ||
            existingAttempt['scorable_questions'] != scorableQuestions.length) {
          throw StateError('Assessment questions have changed.');
        }
      }

      final values = <String, Object?>{
        'user_id': userId,
        'assessment_id': assessment.id,
        'assessment_version': assessment.version,
        'assessment_title': assessment.title,
        'status': complete ? 'completed' : 'in_progress',
        'current_question_index': currentQuestionIndex,
        'total_questions': questions.length,
        'scorable_questions': scorableQuestions.length,
        'matched_answers': matchedAnswers,
        'match_percentage': matchPercentage,
        'scoring_version': 1,
        'started_at': existingAttempt == null
            ? nowText
            : existingAttempt['started_at'],
        'updated_at': nowText,
        'completed_at': complete ? nowText : null,
      };

      final int savedAttemptId;

      if (attemptId == null) {
        savedAttemptId = await txn.insert('assessment_attempts', values);
      } else {
        savedAttemptId = attemptId;

        final updatedCount = await txn.update(
          'assessment_attempts',
          values,
          where: 'id = ? AND user_id = ?',
          whereArgs: [savedAttemptId, userId],
        );

        if (updatedCount != 1) {
          throw StateError('Unable to update the attempt.');
        }
      }

      final previousRows = await txn.query(
        'assessment_answers',
        where: 'attempt_id = ?',
        whereArgs: [savedAttemptId],
      );

      final previousAnswers = <String, Map<String, Object?>>{
        for (final row in previousRows) row['question_id'] as String: row,
      };

      // نستبدل إجابات هذه المحاولة بالنسخة الكاملة المرسلة.
      // الحذف والإضافة ضمن نفس المعاملة.
      await txn.delete(
        'assessment_answers',
        where: 'attempt_id = ?',
        whereArgs: [savedAttemptId],
      );

      final batch = txn.batch();

      for (final question in questions) {
        final answer = savedAnswers[question.id];

        if (answer == null) {
          continue;
        }

        final previous = previousAnswers[question.id];

        final answeredAt =
            previous != null && previous['selected_answer'] == answer
            ? previous['answered_at']
            : nowText;

        batch.insert('assessment_answers', {
          'attempt_id': savedAttemptId,
          'question_id': question.id,
          'question_order': question.order,
          'question_text': question.text,
          'selected_answer': answer,
          'condition_answer': question.conditionAnswer,
          'comparison_answer': question.comparisonAnswer,
          'is_scorable': question.isScorable ? 1 : 0,
          'answered_at': answeredAt,
        });
      }

      await batch.commit(noResult: true);

      return AssessmentAttemptModel.fromMap({...values, 'id': savedAttemptId});
    });
  }

  // سجل النتائج المكتملة للمستخدم
  Future<List<AssessmentAttemptModel>> getHistory({required int userId}) async {
    final db = await _database.database;

    final rows = await db.query(
      'assessment_attempts',
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, 'completed'],
      orderBy: 'completed_at DESC, id DESC',
    );

    return rows.map((row) => AssessmentAttemptModel.fromMap(row)).toList();
  }

  // المحاولات غير المكتملة للمستخدم
  Future<List<AssessmentAttemptModel>> getDrafts({required int userId}) async {
    final db = await _database.database;

    final rows = await db.query(
      'assessment_attempts',
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, 'in_progress'],
      orderBy: 'updated_at DESC, id DESC',
    );

    return rows.map((row) => AssessmentAttemptModel.fromMap(row)).toList();
  }

  // الحصول على محاولة محددة تابعة للمستخدم
  Future<AssessmentAttemptModel> getById({
    required int attemptId,
    required int userId,
  }) async {
    final db = await _database.database;

    final row = await _findOwnedAttempt(
      db,
      attemptId: attemptId,
      userId: userId,
    );

    return AssessmentAttemptModel.fromMap(row);
  }

  // استرجاع الإجابات لاستكمال محاولة
  Future<Map<String, String>> getAnswers({
    required int attemptId,
    required int userId,
  }) async {
    final rows = await getAnswerDetails(attemptId: attemptId, userId: userId);

    return {
      for (final row in rows)
        row['question_id'] as String: row['selected_answer'] as String,
    };
  }

  // تفاصيل الإجابات مع نصوص الأسئلة المحفوظة
  Future<List<Map<String, Object?>>> getAnswerDetails({
    required int attemptId,
    required int userId,
  }) async {
    final db = await _database.database;

    return db.transaction((txn) async {
      await _findOwnedAttempt(txn, attemptId: attemptId, userId: userId);

      return txn.query(
        'assessment_answers',
        where: 'attempt_id = ?',
        whereArgs: [attemptId],
        orderBy: 'question_order ASC',
      );
    });
  }

  // حذف محاولة وإجاباتها تلقائيًا عبر ON DELETE CASCADE
  Future<void> deleteAttempt({
    required int attemptId,
    required int userId,
  }) async {
    final db = await _database.database;

    final deletedCount = await db.delete(
      'assessment_attempts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [attemptId, userId],
    );

    if (deletedCount != 1) {
      throw StateError('Attempt not found.');
    }
  }

  // البحث مع التأكد من أن المحاولة تخص المستخدم
  Future<Map<String, Object?>> _findOwnedAttempt(
    DatabaseExecutor executor, {
    required int attemptId,
    required int userId,
  }) async {
    final rows = await executor.query(
      'assessment_attempts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [attemptId, userId],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw StateError('Attempt not found.');
    }

    return rows.first;
  }
}
