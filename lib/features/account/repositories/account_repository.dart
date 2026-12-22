import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../auth/models/auth_exception.dart';
import '../../auth/models/user_model.dart';

class AccountRepository {
  AccountRepository({required AppDatabase database}) : _database = database;

  final AppDatabase _database;

  Future<UserModel> updateProfile({
    required int userId,
    required String username,
    required String phone,
    required String gender,
  }) async {
    final normalizedUsername = username.trim();

    final normalizedPhone = phone.trim().replaceAll(RegExp(r'[\s()-]'), '');

    final normalizedGender = gender.trim().toLowerCase();

    // التحقق من اسم المستخدم.
    if (normalizedUsername.isEmpty) {
      throw AuthException('Please enter your username.');
    }

    // التحقق من صيغة رقم الهاتف.
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(normalizedPhone)) {
      throw AuthException('Please enter a valid phone number.');
    }

    // التحقق من الجنس.
    if (normalizedGender != 'male' && normalizedGender != 'female') {
      throw AuthException('Please select your gender.');
    }

    final db = await _database.database;

    try {
      return await db.transaction<UserModel>((txn) async {
        // التأكد من وجود الحساب.
        final existingUsers = await txn.query(
          'users',
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [userId],
          limit: 1,
        );

        if (existingUsers.isEmpty) {
          throw AuthException('Account not found.');
        }

        // السماح للمستخدم بالاحتفاظ برقمه الحالي،
        // ومنع استخدام رقم يخص حسابًا آخر.
        final duplicatePhones = await txn.query(
          'users',
          columns: ['id'],
          where: 'phone = ? AND id != ?',
          whereArgs: [normalizedPhone, userId],
          limit: 1,
        );

        if (duplicatePhones.isNotEmpty) {
          throw AuthException('This phone number is already in use.');
        }

        final updatedRows = await txn.update(
          'users',
          {
            'username': normalizedUsername,
            'phone': normalizedPhone,
            'gender': normalizedGender,
          },
          where: 'id = ?',
          whereArgs: [userId],
          conflictAlgorithm: ConflictAlgorithm.abort,
        );

        if (updatedRows != 1) {
          throw AuthException('Unable to update your account.');
        }

        // إعادة بيانات الحساب بعد التعديل.
        final updatedUsers = await txn.query(
          'users',
          columns: ['id', 'username', 'phone', 'gender', 'created_at'],
          where: 'id = ?',
          whereArgs: [userId],
          limit: 1,
        );

        return UserModel.fromMap(updatedUsers.single);
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw AuthException('This phone number is already in use.');
      }

      rethrow;
    }
  }
}
