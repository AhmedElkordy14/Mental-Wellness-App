import '../../assessments/models/assessment_attempt_model.dart';

// الكلاس الأساسي لحالات سجل النتائج.
abstract class HistoryState {
  const HistoryState();
}

// الحالة الأولية قبل طلب النتائج.
class HistoryInitial extends HistoryState {
  const HistoryInitial();
}

// جارٍ تحميل النتائج من قاعدة البيانات.
class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

// تم تحميل النتائج بنجاح.
class HistoryLoaded extends HistoryState {
  HistoryLoaded({required List<AssessmentAttemptModel> attempts})
    : attempts = List<AssessmentAttemptModel>.unmodifiable(attempts);

  final List<AssessmentAttemptModel> attempts;

  bool get isEmpty => attempts.isEmpty;
}

// حدث خطأ أثناء تحميل النتائج.
class HistoryFailure extends HistoryState {
  const HistoryFailure({required this.message});

  final String message;
}
