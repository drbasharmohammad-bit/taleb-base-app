import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/repository.dart';
import '../exam/exam_screen.dart';
import '../session/question_session_screen.dart';

/// CategoryTreeScreen عندهم: وحدة ← فصل ← درس بعدّادات الأسئلة والدورات.
class CategoryTreeScreen extends ConsumerWidget {
  const CategoryTreeScreen({
    super.key,
    required this.branch,
    required this.node,
    required this.path,
  });

  final Branch branch;
  final CategoryNode node;
  final List<String> path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(branchDataProvider(branch)).valueOrNull;
    final lesson = data?.lessons[node.id];
    final hasQuestions = lesson != null && lesson.questions.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(node.name)),
      body: ListView(
        children: [
          if (hasQuestions) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: const Text('أسئلة الدرس'),
                subtitle: Text('${lesson.questions.length} سؤالًا'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuestionSessionScreen(
                      title: node.name,
                      questions: lesson.questions,
                      passages: lesson.passages,
                    ),
                  ),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('امتحان الدرس'),
                subtitle: const Text('امتحان موقوت من أسئلة الاختيار'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExamScreen(
                      title: node.name,
                      questions: lesson.questions
                          .where((q) => q.isChoice)
                          .toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
          for (final child in node.children)
            Card(
              child: ListTile(
                title: Text(child.name),
                subtitle: Text(
                    '${child.questionsCount} سؤالًا · دورات ${child.examQuestionsCount}'),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategoryTreeScreen(
                      branch: branch,
                      node: child,
                      path: [...path, child.name],
                    ),
                  ),
                ),
              ),
            ),
          if (!hasQuestions && node.children.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('لا أسئلة هنا بعد')),
            ),
        ],
      ),
    );
  }
}
