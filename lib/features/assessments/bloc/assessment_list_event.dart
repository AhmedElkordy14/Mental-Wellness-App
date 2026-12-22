abstract class AssessmentListEvent {
  const AssessmentListEvent();
}

// تحميل قائمة التقييمات أو إعادة المحاولة
class AssessmentListRequested extends AssessmentListEvent {
  const AssessmentListRequested();
}

// تغيير نص البحث
class AssessmentSearchChanged extends AssessmentListEvent {
  const AssessmentSearchChanged(this.query);

  final String query;
}
