import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/assessment_model.dart';

class AssessmentRepository {
  AssessmentRepository({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;

  static const String _filePath = 'assets/data/assessments.json';

  // الاحتفاظ بالبيانات بعد أول تحميل ناجح
  List<AssessmentModel>? _cachedAssessments;

  Future<List<AssessmentModel>> getAll() async {
    final cached = _cachedAssessments;

    if (cached != null) {
      return cached;
    }

    // قراءة الملف كنص
    final jsonText = await _assetBundle.loadString(_filePath);

    // تحويل النص إلى بيانات
    final decoded = jsonDecode(jsonText);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'The assessments file must contain a JSON object.',
      );
    }

    // قائمة التقييمات موجودة داخل المفتاح assessments
    final assessmentsJson = decoded['assessments'];

    if (assessmentsJson is! List) {
      throw const FormatException(
        'The assessments list is missing or invalid.',
      );
    }

    final assessments = assessmentsJson.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid assessment data.');
      }

      return AssessmentModel.fromJson(item);
    }).toList();

    final result = List<AssessmentModel>.unmodifiable(assessments);

    _cachedAssessments = result;

    return result;
  }

  // الحصول على تقييم معيّن باستخدام معرّفه
  Future<AssessmentModel> getById(String id) async {
    final assessments = await getAll();

    for (final assessment in assessments) {
      if (assessment.id == id) {
        return assessment;
      }
    }

    throw StateError('Assessment not found: $id');
  }
}
