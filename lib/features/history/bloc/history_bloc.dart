import 'package:flutter_bloc/flutter_bloc.dart';

import '../../assessments/repositories/attempt_repository.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc({
    required AttemptRepository attemptRepository,
    required int userId,
  }) : _attemptRepository = attemptRepository,
       _userId = userId,
       super(const HistoryInitial()) {
    on<HistoryRequested>(_onHistoryRequested);
  }

  final AttemptRepository _attemptRepository;
  final int _userId;

  Future<void> _onHistoryRequested(
    HistoryRequested event,
    Emitter<HistoryState> emit,
  ) async {
    // منع إرسال طلب جديد أثناء تحميل النتائج.
    if (state is HistoryLoading) {
      return;
    }

    emit(const HistoryLoading());

    try {
      // جلب الفحوصات المكتملة للمستخدم الحالي فقط.
      final attempts = await _attemptRepository.getHistory(userId: _userId);

      emit(HistoryLoaded(attempts: attempts));
    } catch (_) {
      emit(
        const HistoryFailure(
          message: 'Unable to load your history. Please try again.',
        ),
      );
    }
  }
}
