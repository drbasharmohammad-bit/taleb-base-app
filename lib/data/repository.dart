import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';

/// مصدر الحقيقة المحلي الوحيد (أوفلاين-أول كما ببنيتهم):
/// البيانات مضغوطة داخل الأصول، تُفك مرة واحدة لكل فرع وتُخزَّن بالذاكرة.
class QuestionRepository {
  final _cache = <Branch, BranchData>{};

  Future<BranchData> load(Branch branch) async {
    final cached = _cache[branch];
    if (cached != null) return cached;
    final bytes = await rootBundle.load('assets/data/${branch.assetKey}.json.gz');
    final jsonText = utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
    final root = jsonDecode(jsonText) as Map<String, dynamic>;
    final subjects = [
      for (final s in (root['subjects'] as List))
        CategoryNode.fromJson(s as Map<String, dynamic>),
    ];
    final lessons = <int, LessonData>{};
    (root['nodes'] as Map<String, dynamic>).forEach((key, value) {
      final node = value as Map<String, dynamic>;
      lessons[int.parse(key)] = LessonData(
        path: [for (final p in (node['path'] as List)) '$p'],
        questions: [
          for (final q in (node['questions'] as List))
            Question.fromJson(q as Map<String, dynamic>),
        ],
        passages: [
          for (final p in (node['passages'] as List))
            Passage.fromJson(p as Map<String, dynamic>),
        ],
      );
    });
    final data = BranchData(subjects: subjects, lessons: lessons);
    _cache[branch] = data;
    return data;
  }
}

final repositoryProvider = Provider<QuestionRepository>((_) => QuestionRepository());

final branchDataProvider =
    FutureProvider.family<BranchData, Branch>((ref, branch) {
  return ref.watch(repositoryProvider).load(branch);
});
