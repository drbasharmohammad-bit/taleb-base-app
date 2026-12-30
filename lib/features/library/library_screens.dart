import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/html_text.dart';
import '../../data/models.dart';
import '../../data/progress_store.dart';
import '../../data/repository.dart';
import '../session/question_session_screen.dart';

/// MyFavoritesScreen / WrongAnswersScreen / SearchScreen عندهم.
class _QuestionListScreen extends ConsumerWidget {
  const _QuestionListScreen({
    required this.branch,
    required this.title,
    required this.pick,
    required this.emptyText,
  });

  final Branch branch;
  final String title;
  final Set<int> Function(ProgressState) pick;
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(branchDataProvider(branch)).valueOrNull;
    final ids = pick(ref.watch(progressProvider));
    final found = <(List<String>, Question)>[];
    if (data != null) {
      for (final lesson in data.lessons.values) {
        for (final q in lesson.questions) {
          if (ids.contains(q.id)) found.add((lesson.path, q));
        }
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: found.isEmpty
          ? Center(child: Text(emptyText))
          : ListView(
              children: [
                for (final (path, q) in found)
                  Card(
                    child: ListTile(
                      title: Text(plainText(q.title),
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(path.join(' ← ')),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuestionSessionScreen(
                              title: title, questions: [q]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.branch});
  final Branch branch;

  @override
  Widget build(BuildContext context) => _QuestionListScreen(
        branch: branch,
        title: 'المفضلة',
        pick: (p) => p.favorites,
        emptyText: 'لا أسئلة مفضلة بعد — نجّم سؤالًا من جلسته',
      );
}

class MistakesScreen extends StatelessWidget {
  const MistakesScreen({super.key, required this.branch});
  final Branch branch;

  @override
  Widget build(BuildContext context) => _QuestionListScreen(
        branch: branch,
        title: 'أخطائي',
        pick: (p) => p.mistakes,
        emptyText: 'لا أخطاء مسجلة — أحسنت جداً',
      );
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, required this.branch});
  final Branch branch;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(branchDataProvider(widget.branch)).valueOrNull;
    final results = <(List<String>, Question)>[];
    if (data != null && _query.trim().length >= 2) {
      final needle = _query.trim();
      for (final lesson in data.lessons.values) {
        for (final q in lesson.questions) {
          if (plainText(q.title).contains(needle)) {
            results.add((lesson.path, q));
            if (results.length >= 100) break;
          }
        }
        if (results.length >= 100) break;
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('بحث عام')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SearchBar(
              hintText: 'ابحث عن سؤال',
              leading: const Icon(Icons.search),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('اكتب كلمتين على الأقل للبحث'))
                : ListView(
                    children: [
                      for (final (path, q) in results)
                        Card(
                          child: ListTile(
                            title: Text(plainText(q.title),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            subtitle: Text(path.join(' ← ')),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QuestionSessionScreen(
                                    title: 'بحث', questions: [q]),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
