import '../../auth/models/user_model.dart';

// الكلاس الأساسي لحالات تعديل الحساب.
abstract class AccountState {
  const AccountState();
}

// الحالة الأولية قبل حفظ التعديلات.
class AccountInitial extends AccountState {
  const AccountInitial();
}

// جارٍ حفظ التعديلات في قاعدة البيانات.
class AccountSaving extends AccountState {
  const AccountSaving();
}

// تم حفظ التعديلات بنجاح.
class AccountUpdateSuccess extends AccountState {
  const AccountUpdateSuccess({required this.user});

  final UserModel user;
}

// حدث خطأ أثناء حفظ التعديلات.
class AccountFailure extends AccountState {
  const AccountFailure({required this.message});

  final String message;
}
