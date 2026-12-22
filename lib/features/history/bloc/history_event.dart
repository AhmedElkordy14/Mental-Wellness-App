// الكلاس الأساسي لأحداث سجل النتائج.
abstract class HistoryEvent {
  const HistoryEvent();
}

// طلب تحميل النتائج المحفوظة أو إعادة تحميلها.
class HistoryRequested extends HistoryEvent {
  const HistoryRequested();
}
