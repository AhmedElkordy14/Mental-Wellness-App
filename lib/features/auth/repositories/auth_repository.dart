import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/password_hasher.dart';
import '../models/auth_exception.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository({
    required AppDatabase database,
    required PasswordHasher passwordHasher,
  }) : _database = database,
       _passwordHasher = passwordHasher;

  final AppDatabase _database;
  final PasswordHasher _passwordHasher;

  static const List<String> _profileColumns = [
    'id',
    'username',
    'email',
    'phone',
    'gender',
    'created_at',
  ];

  String _normalizePhone(String phone) {
    return phone.trim().replaceAll(RegExp(r'[\s()-]'), '');
  }

  String _normalizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  bool _isValidPhone(String phone) {
    return RegExp(r'^\+?[0-9]{7,15}$').hasMatch(phone);
  }

  // تحقق مبدئي من الصيغة، وليس تحققًا من ملكية البريد.
  bool _isValidEmail(String email) {
    return email.length <= 254 &&
        RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }

  Future<bool> _verifyPassword(Map<String, Object?> userData, String password) {
    return _passwordHasher.verifyPassword(
      password: password,
      storedHash: userData['password_hash'] as String,
      storedSalt: userData['password_salt'] as String,
      iterations: userData['password_iterations'] as int,
    );
  }

  // إنشاء حساب جديد بالإيميل.
  Future<UserModel> register({
    required String username,
    required String email,
    required String phone,
    required String password,
    required String gender,
  }) async {
    final normalizedUsername = username.trim();
    final normalizedEmail = _normalizeEmail(email);
    final normalizedPhone = _normalizePhone(phone);
    final normalizedGender = gender.trim().toLowerCase();

    if (normalizedUsername.isEmpty) {
      throw AuthException('Please enter your username.');
    }

    if (!_isValidEmail(normalizedEmail)) {
      throw AuthException('Please enter a valid email address.');
    }

    if (!_isValidPhone(normalizedPhone)) {
      throw AuthException('Please enter a valid phone number.');
    }

    if (password.length < 8) {
      throw AuthException('Password must contain at least 8 characters.');
    }

    if (normalizedGender != 'male' && normalizedGender != 'female') {
      throw AuthException('Please select your gender.');
    }

    final db = await _database.database;

    final existingEmails = await db.query(
      'users',
      columns: ['id'],
      where: 'email = ? COLLATE NOCASE',
      whereArgs: [normalizedEmail],
      limit: 1,
    );

    if (existingEmails.isNotEmpty) {
      throw AuthException('This email address is already registered.');
    }

    final existingPhones = await db.query(
      'users',
      columns: ['id'],
      where: 'phone = ?',
      whereArgs: [normalizedPhone],
      limit: 1,
    );

    if (existingPhones.isNotEmpty) {
      throw AuthException('This phone number is already registered.');
    }

    final passwordData = await _passwordHasher.hashPassword(password);

    final createdAt = DateTime.now().toUtc().toIso8601String();

    final userData = <String, Object?>{
      'username': normalizedUsername,
      'email': normalizedEmail,
      'phone': normalizedPhone,
      'gender': normalizedGender,
      'created_at': createdAt,
      'password_hash': passwordData['password_hash'],
      'password_salt': passwordData['password_salt'],
      'password_iterations': passwordData['password_iterations'],
    };

    try {
      final userId = await db.insert(
        'users',
        userData,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      return UserModel.fromMap({
        'id': userId,
        'username': normalizedUsername,
        'email': normalizedEmail,
        'phone': normalizedPhone,
        'gender': normalizedGender,
        'created_at': createdAt,
      });
    } on DatabaseException catch (error) {
      // قيد UNIQUE يحمي من التكرار حتى عند تزامن الطلبات.
      if (error.isUniqueConstraintError()) {
        throw AuthException(
          'The email address or phone number is already registered.',
        );
      }

      rethrow;
    }
  }

  // تسجيل الدخول بالإيميل وكلمة المرور.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);

    if (!_isValidEmail(normalizedEmail)) {
      throw AuthException('Please enter a valid email address.');
    }

    if (password.isEmpty) {
      throw AuthException('Please enter your password.');
    }

    final db = await _database.database;

    final users = await db.query(
      'users',
      where: 'email = ? COLLATE NOCASE',
      whereArgs: [normalizedEmail],
      limit: 1,
    );

    if (users.isEmpty) {
      throw AuthException('Incorrect email or password.');
    }

    final userData = users.first;

    final isPasswordValid = await _verifyPassword(userData, password);

    if (!isPasswordValid) {
      throw AuthException('Incorrect email or password.');
    }

    return UserModel.fromMap(userData);
  }

  // ربط حساب قديم بالإيميل بعد التحقق من بياناته القديمة.
  // لا تغيّر هذه الدالة إيميل حساب مرتبط مسبقًا.
  Future<UserModel> linkEmailToLegacyAccount({
    required String phone,
    required String password,
    required String email,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    final normalizedEmail = _normalizeEmail(email);

    if (!_isValidPhone(normalizedPhone)) {
      throw AuthException('Please enter a valid phone number.');
    }

    if (!_isValidEmail(normalizedEmail)) {
      throw AuthException('Please enter a valid email address.');
    }

    if (password.isEmpty) {
      throw AuthException('Please enter your password.');
    }

    final db = await _database.database;

    final users = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [normalizedPhone],
      limit: 1,
    );

    if (users.isEmpty) {
      throw AuthException('Incorrect phone number or password.');
    }

    final userData = users.first;

    final isPasswordValid = await _verifyPassword(userData, password);

    if (!isPasswordValid) {
      throw AuthException('Incorrect phone number or password.');
    }

    if (userData['email'] != null) {
      throw AuthException(
        'This account already has an email. Please log in with it.',
      );
    }

    final userId = userData['id'] as int;

    try {
      return await db.transaction<UserModel>((txn) async {
        final existingEmails = await txn.query(
          'users',
          columns: ['id'],
          where: 'email = ? COLLATE NOCASE',
          whereArgs: [normalizedEmail],
          limit: 1,
        );

        if (existingEmails.isNotEmpty) {
          throw AuthException('This email address is already registered.');
        }

        // التأكد أن الحساب لم يتغير أثناء التحقق من كلمة المرور.
        final updatedRows = await txn.update(
          'users',
          {'email': normalizedEmail},
          where: '''
            id = ?
            AND email IS NULL
            AND phone = ?
            AND password_hash = ?
            AND password_salt = ?
            AND password_iterations = ?
          ''',
          whereArgs: [
            userId,
            normalizedPhone,
            userData['password_hash'],
            userData['password_salt'],
            userData['password_iterations'],
          ],
          conflictAlgorithm: ConflictAlgorithm.abort,
        );

        if (updatedRows != 1) {
          throw AuthException('Your account has changed. Please try again.');
        }

        final updatedUsers = await txn.query(
          'users',
          columns: _profileColumns,
          where: 'id = ?',
          whereArgs: [userId],
          limit: 1,
        );

        return UserModel.fromMap(updatedUsers.single);
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw AuthException('This email address is already registered.');
      }

      rethrow;
    }
  }

  // جلب بيانات المستخدم عند استعادة الجلسة المحفوظة.
  Future<UserModel?> getUserById(int userId) async {
    if (userId <= 0) {
      return null;
    }

    final db = await _database.database;

    final users = await db.query(
      'users',
      columns: _profileColumns,
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (users.isEmpty) {
      return null;
    }

    return UserModel.fromMap(users.first);
  }
}
