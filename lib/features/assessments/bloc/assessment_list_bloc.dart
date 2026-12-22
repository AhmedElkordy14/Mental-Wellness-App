import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/assessment_model.dart';
import '../repositories/assessment_repository.dart';
import 'assessment_list_event.dart';
import 'assessment_list_state.dart';

class AssessmentListBloc
    extends Bloc<AssessmentListEvent, AssessmentListState> {
  AssessmentListBloc({required AssessmentRepository assessmentRepository})
    : _assessmentRepository = assessmentRepository,
      super(const AssessmentListInitial()) {
    on<AssessmentListRequested>(_onRequested);
    on<AssessmentSearchChanged>(_onSearchChanged);
  }

  final AssessmentRepository _assessmentRepository;

  List<AssessmentModel> _allAssessments = [];
  String _query = '';

  // تحميل جميع التقييمات
  Future<void> _onRequested(
    AssessmentListRequested event,
    Emitter<AssessmentListState> emit,
  ) async {
    if (state is AssessmentListLoading) {
      return;
    }

    emit(const AssessmentListLoading());

    try {
      _allAssessments = await _assessmentRepository.getAll();

      _emitFilteredAssessments(emit);
    } catch (_) {
      emit(
        const AssessmentListFailure(
          'Unable to load assessments. Please try again.',
        ),
      );
    }
  }

  // البحث ضمن التقييمات المحمّلة
  void _onSearchChanged(
    AssessmentSearchChanged event,
    Emitter<AssessmentListState> emit,
  ) {
    _query = event.query;

    if (state is AssessmentListLoaded) {
      _emitFilteredAssessments(emit);
    }
  }

  // إصدار قائمة النتائج حسب نص البحث
  void _emitFilteredAssessments(Emitter<AssessmentListState> emit) {
    final searchText = _query.trim().toLowerCase();

    final filtered = _allAssessments.where((assessment) {
      return assessment.title.toLowerCase().contains(searchText);
    }).toList();

    emit(AssessmentListLoaded(assessments: filtered, query: _query));
  }
}
