import '../models/user_model.dart';

abstract class AuthEvent {
  const AuthEvent();
}

// فحص الجلسة المحفوظة.
class AuthSessionCheckRequested extends AuthEvent {
  const AuthSessionCheckRequested();
}

// إنشاء حساب جديد.
class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.username,
    required this.email,
    required this.phone,
    required this.password,
    required this.gender,
  });

  final String username;
  final String email;
  final String phone;
  final String password;
  final String gender;
}

// تسجيل الدخول بالإيميل.
class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});

  final String email;
  final String password;
}

// تسجيل الخروج.
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

// تحديث بيانات الحساب الحالي.
class AuthUserUpdated extends AuthEvent {
  const AuthUserUpdated({required this.user});

  final UserModel user;
}
