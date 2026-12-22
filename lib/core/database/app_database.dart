import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const String _databaseName = 'mental_wellness.db';
  static const int _databaseVersion = 3;

  Future<Database>? _databaseFuture;

  Future<Database> get database {
    return _databaseFuture ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    try {
      final databasesDirectory = await getDatabasesPath();

      final databasePath = path.join(databasesDirectory, _databaseName);

      return await openDatabase(
        databasePath,
        version: _databaseVersion,
        onConfigure: _configureDatabase,
        onCreate: _createDatabase,
        onUpgrade: _upgradeDatabase,
      );
    } catch (_) {
      _databaseFuture = null;
      rethrow;
    }
  }

  Future<void> _configureDatabase(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // إنشاء قاعدة جديدة.
  Future<void> _createDatabase(Database db, int version) async {
    await _createUsersTable(db);
    await _createEmailIndex(db);
    await _createAssessmentTables(db);
  }

  // ترقية القاعدة الموجودة مع الاحتفاظ بالبيانات.
  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createAssessmentTables(db);
    }

    if (oldVersion < 3) {
      // الحسابات القديمة تبقى دون بريد حتى يضيفه أصحابها.
      await db.execute('''
        ALTER TABLE users
        ADD COLUMN email TEXT COLLATE NOCASE
        CHECK (
          email IS NULL
          OR (
            length(trim(email)) > 0
            AND email = trim(email)
          )
        )
      ''');

      await _createEmailIndex(db);
    }
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        username TEXT NOT NULL,

        email TEXT COLLATE NOCASE
          CHECK (
            email IS NULL
            OR (
              length(trim(email)) > 0
              AND email = trim(email)
            )
          ),

        phone TEXT NOT NULL UNIQUE,

        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        password_iterations INTEGER NOT NULL,

        gender TEXT NOT NULL
          CHECK (gender IN ('male', 'female')),

        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createEmailIndex(Database db) async {
    // منع تكرار البريد دون التفريق بين الأحرف الكبيرة والصغيرة.
    // يسمح بأكثر من حساب قديم بقيمة NULL.
    await db.execute('''
      CREATE UNIQUE INDEX idx_users_email_unique
      ON users (email COLLATE NOCASE)
      WHERE email IS NOT NULL
    ''');
  }

  Future<void> _createAssessmentTables(Database db) async {
    // محاولات التقييم.
    await db.execute('''
      CREATE TABLE assessment_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        user_id INTEGER NOT NULL,

        assessment_id TEXT NOT NULL,
        assessment_version INTEGER NOT NULL
          CHECK (assessment_version > 0),
        assessment_title TEXT NOT NULL,

        status TEXT NOT NULL DEFAULT 'in_progress'
          CHECK (status IN ('in_progress', 'completed')),

        current_question_index INTEGER NOT NULL DEFAULT 0,

        total_questions INTEGER NOT NULL
          CHECK (total_questions > 0),

        scorable_questions INTEGER NOT NULL
          CHECK (
            scorable_questions >= 0
            AND scorable_questions <= total_questions
          ),

        matched_answers INTEGER,
        match_percentage REAL,

        scoring_version INTEGER NOT NULL DEFAULT 1
          CHECK (scoring_version > 0),

        started_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        completed_at TEXT,

        FOREIGN KEY (user_id)
          REFERENCES users(id)
          ON DELETE CASCADE,

        CHECK (
          current_question_index >= 0
          AND current_question_index < total_questions
        ),

        CHECK (
          matched_answers IS NULL
          OR (
            matched_answers >= 0
            AND matched_answers <= scorable_questions
          )
        ),

        CHECK (
          match_percentage IS NULL
          OR (
            match_percentage >= 0
            AND match_percentage <= 100
          )
        ),

        CHECK (
          (
            status = 'in_progress'
            AND completed_at IS NULL
            AND matched_answers IS NULL
            AND match_percentage IS NULL
          )
          OR
          (
            status = 'completed'
            AND completed_at IS NOT NULL
            AND scorable_questions > 0
            AND matched_answers IS NOT NULL
            AND match_percentage IS NOT NULL
          )
        )
      )
    ''');

    // إجابات كل محاولة.
    await db.execute('''
      CREATE TABLE assessment_answers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        attempt_id INTEGER NOT NULL,
        question_id TEXT NOT NULL,

        question_order INTEGER NOT NULL
          CHECK (question_order > 0),
        question_text TEXT NOT NULL,

        selected_answer TEXT NOT NULL
          CHECK (selected_answer IN ('Y', 'N')),

        condition_answer TEXT NOT NULL,
        comparison_answer TEXT NOT NULL,

        is_scorable INTEGER NOT NULL
          CHECK (is_scorable IN (0, 1)),

        answered_at TEXT NOT NULL,

        FOREIGN KEY (attempt_id)
          REFERENCES assessment_attempts(id)
          ON DELETE CASCADE,

        UNIQUE (attempt_id, question_id),

        CHECK (
          is_scorable = 0
          OR (
            condition_answer IN ('Y', 'N')
            AND comparison_answer IN ('Y', 'N')
            AND condition_answer <> comparison_answer
          )
        )
      )
    ''');

    // تسريع عرض سجل النتائج.
    await db.execute('''
      CREATE INDEX idx_attempts_user_status_completed
      ON assessment_attempts (
        user_id,
        status,
        completed_at DESC
      )
    ''');

    // تسريع البحث عن محاولات تقييم معين.
    await db.execute('''
      CREATE INDEX idx_attempts_user_assessment_status
      ON assessment_attempts (
        user_id,
        assessment_id,
        status
      )
    ''');
  }
}
