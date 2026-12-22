// الكلاس الأساسي لأحداث الحساب.
abstract class AccountEvent {
  const AccountEvent();
}

// طلب حفظ تعديلات بيانات الحساب.
class AccountUpdateRequested extends AccountEvent {
  const AccountUpdateRequested({
    required this.username,
    required this.phone,
    required this.gender,
  });

  final String username;
  final String phone;
  final String gender;
}
