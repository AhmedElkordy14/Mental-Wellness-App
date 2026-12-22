import '../models/assessment_model.dart';

abstract class AssessmentListState {
  const AssessmentListState();
}

class AssessmentListInitial extends AssessmentListState {
  const AssessmentListInitial();
}

class AssessmentListLoading extends AssessmentListState {
  const AssessmentListLoading();
}

class AssessmentListLoaded extends AssessmentListState {
  AssessmentListLoaded({
    required List<AssessmentModel> assessments,
    required this.query,
  }) : assessments = List<AssessmentModel>.unmodifiable(assessments);

  final List<AssessmentModel> assessments;
  final String query;
}

class AssessmentListFailure extends AssessmentListState {
  const AssessmentListFailure(this.message);

  final String message;
}
