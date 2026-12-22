class UserModel {
  const UserModel({
    required this.id,
    required this.username,
    this.email,
    required this.phone,
    required this.gender,
    required this.createdAt,
  });

  final int id;
  final String username;
  final String? email;
  final String phone;
  final String gender;
  final DateTime createdAt;

  // هل الحساب مرتبط ببريد إلكتروني؟
  bool get hasEmail => email != null && email!.trim().isNotEmpty;

  // تحويل سجل SQLite إلى كائن UserModel.
  factory UserModel.fromMap(Map<String, Object?> map) {
    return UserModel(
      id: map['id'] as int,
      username: map['username'] as String,
      email: map['email'] as String?,
      phone: map['phone'] as String,
      gender: map['gender'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
