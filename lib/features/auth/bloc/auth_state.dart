import '../models/user_model.dart';

// الكلاس الأساسي لحالات المصادقة.
abstract class AuthState {
  const AuthState();
}

// المستخدم غير مسجّل الدخول، أو لم تُفحص الجلسة بعد.
class AuthInitial extends AuthState {
  const AuthInitial();
}

// جارٍ تنفيذ عملية الدخول أو التسجيل أو فحص الجلسة.
class AuthLoading extends AuthState {
  const AuthLoading();
}

// المستخدم مسجّل الدخول.
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user});

  final UserModel user;
}

// فشل تنفيذ العملية.
class AuthFailure extends AuthState {
  const AuthFailure({required this.message});

  final String message;
}
