/// نماذج البيانات — مطابقة لبنية «طالب» المستخرجة من الحزمة والسحب:
/// مادة ← وحدة ← فصل ← درس، وسؤال بأنماط REVEAL / CHOOSE_CORRECT / CHOOSE_INCORRECT.
library;

enum Branch {
  scientific('scientific', 'بكالوريا علمي'),
  literary('literary', 'بكالوريا أدبي'),
  grade9('grade9', 'الصف التاسع');

  const Branch(this.assetKey, this.label);
  final String assetKey;
  final String label;
}

class CategoryNode {
  const CategoryNode({
    required this.id,
    required this.name,
    required this.type,
    required this.questionsCount,
    required this.examQuestionsCount,
    required this.ltr,
    required this.children,
  });

  factory CategoryNode.fromJson(Map<String, dynamic> j) => CategoryNode(
        id: j['id'] as int,
        name: j['name'] as String,
        type: j['type'] as String?,
        questionsCount: j['q'] as int? ?? 0,
        examQuestionsCount: j['eq'] as int? ?? 0,
        ltr: j['ltr'] as bool? ?? false,
        children: [
          for (final c in (j['children'] as List? ?? []))
            CategoryNode.fromJson(c as Map<String, dynamic>),
        ],
      );

  final int id;
  final String name;
  final String? type;
  final int questionsCount;
  final int examQuestionsCount;
  final bool ltr;
  final List<CategoryNode> children;

  bool get isLeaf => children.isEmpty;
}

class Answer {
  const Answer({required this.title, required this.correct, this.description});

  factory Answer.fromJson(Map<String, dynamic> j) => Answer(
        title: j['t'] as String? ?? '',
        correct: j['c'] as bool? ?? false,
        description: j['d'] as String?,
      );

  final String title;
  final bool correct;
  final String? description;
}

enum QuestionStyle { reveal, chooseCorrect, chooseIncorrect, unknown }

QuestionStyle styleFrom(String? s) => switch (s) {
      'REVEAL' => QuestionStyle.reveal,
      'CHOOSE_CORRECT' => QuestionStyle.chooseCorrect,
      'CHOOSE_INCORRECT' => QuestionStyle.chooseIncorrect,
      _ => QuestionStyle.unknown,
    };

class Question {
  const Question({
    required this.id,
    required this.title,
    required this.description,
    required this.style,
    required this.ltr,
    required this.sessions,
    required this.passageId,
    required this.answers,
  });

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: j['id'] as int,
        title: j['t'] as String? ?? '',
        description: j['d'] as String?,
        style: styleFrom(j['s'] as String?),
        ltr: j['ltr'] as bool? ?? false,
        sessions: [for (final s in (j['sess'] as List? ?? [])) '$s'],
        passageId: j['pid'] as int?,
        answers: [
          for (final a in (j['a'] as List? ?? []))
            Answer.fromJson(a as Map<String, dynamic>),
        ],
      );

  final int id;
  final String title;
  final String? description;
  final QuestionStyle style;
  final bool ltr;
  final List<String> sessions;
  final int? passageId;
  final List<Answer> answers;

  bool get isChoice =>
      style == QuestionStyle.chooseCorrect ||
      style == QuestionStyle.chooseIncorrect ||
      (style == QuestionStyle.unknown && answers.length > 1);

  int get correctIndex => answers.indexWhere((a) => a.correct);
}

class Passage {
  const Passage({
    required this.id,
    required this.title,
    required this.ltr,
    required this.language,
    required this.paragraphs,
  });

  factory Passage.fromJson(Map<String, dynamic> j) => Passage(
        id: j['id'] as int,
        title: j['title'] as String?,
        ltr: j['ltr'] as bool? ?? false,
        language: j['lang'] as String?,
        paragraphs: [
          for (final p in (j['paras'] as List? ?? []))
            (
              html: (p as Map<String, dynamic>)['h'] as String? ?? '',
              translation: p['tr'] as String?,
            ),
        ],
      );

  final int id;
  final String? title;
  final bool ltr;
  final String? language;
  final List<({String html, String? translation})> paragraphs;
}

class LessonData {
  const LessonData({
    required this.path,
    required this.questions,
    required this.passages,
  });

  final List<String> path;
  final List<Question> questions;
  final List<Passage> passages;
}

class BranchData {
  const BranchData({required this.subjects, required this.lessons});

  final List<CategoryNode> subjects;
  final Map<int, LessonData> lessons;

  int get totalQuestions =>
      subjects.fold(0, (sum, s) => sum + s.questionsCount);
}
