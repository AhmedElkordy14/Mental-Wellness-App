import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _userIdKey = 'logged_in_user_id';

  // حفظ رقم المستخدم بعد نجاح تسجيل الدخول.
  Future<void> saveUserId(int userId) async {
    if (userId <= 0) {
      throw ArgumentError('Invalid user ID.');
    }

    final preferences = await SharedPreferences.getInstance();

    final saved = await preferences.setInt(_userIdKey, userId);

    if (!saved) {
      throw StateError('Unable to save the session.');
    }
  }

  // قراءة رقم المستخدم عند تشغيل التطبيق.
  Future<int?> getUserId() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getInt(_userIdKey);
  }

  // حذف الجلسة عند تسجيل الخروج.
  Future<void> clearSession() async {
    final preferences = await SharedPreferences.getInstance();

    final removed = await preferences.remove(_userIdKey);

    if (!removed) {
      throw StateError('Unable to clear the session.');
    }
  }
}
