import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

class PasswordHasher {
  static const int defaultIterations = 600000;

  // إنشاء بيانات التجزئة عند تسجيل حساب جديد
  Future<Map<String, Object>> hashPassword(String password) async {
    final random = Random.secure();

    final saltBytes = List<int>.generate(16, (_) => random.nextInt(256));

    final salt = base64Encode(saltBytes);

    final hash = await compute(_derivePasswordHash, <String, Object>{
      'password': password,
      'salt': salt,
      'iterations': defaultIterations,
    });

    return {
      'password_hash': hash,
      'password_salt': salt,
      'password_iterations': defaultIterations,
    };
  }

  // التحقق من كلمة المرور عند تسجيل الدخول
  Future<bool> verifyPassword({
    required String password,
    required String storedHash,
    required String storedSalt,
    required int iterations,
  }) async {
    if (iterations <= 0 || iterations > 2000000) {
      throw const FormatException('Invalid password iteration count.');
    }

    final expectedBytes = base64Decode(storedHash);
    final saltBytes = base64Decode(storedSalt);

    if (expectedBytes.length != 32 || saltBytes.length != 16) {
      throw const FormatException('Invalid stored password data.');
    }

    final calculatedHash = await compute(_derivePasswordHash, <String, Object>{
      'password': password,
      'salt': storedSalt,
      'iterations': iterations,
    });

    final actualBytes = base64Decode(calculatedHash);

    // مقارنة كل البايتات دون التوقف عند أول اختلاف
    var difference = 0;

    for (var i = 0; i < expectedBytes.length; i++) {
      difference |= expectedBytes[i] ^ actualBytes[i];
    }

    return difference == 0;
  }
}

// خارج الكلاس لتشغيل الحساب بواسطة compute
Future<String> _derivePasswordHash(Map<String, Object> data) async {
  final algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: data['iterations'] as int,
    bits: 256,
  );

  final secretKey = await algorithm.deriveKeyFromPassword(
    password: data['password'] as String,
    nonce: base64Decode(data['salt'] as String),
  );

  final bytes = await secretKey.extractBytes();

  return base64Encode(bytes);
}
