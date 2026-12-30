import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/progress_store.dart';
import '../../data/repository.dart';
import '../category/category_tree_screen.dart';
import '../library/library_screens.dart';

/// HomeScreen عندهم: اختيار الصف/الفرع ثم المواد بعدّاداتها.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Branch _branch = Branch.scientific;

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(branchDataProvider(_branch));
    final progress = ref.watch(progressProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('طالب'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'بحث عام',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => SearchScreen(branch: _branch)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.star_outline),
            tooltip: 'المفضلة',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => FavoritesScreen(branch: _branch)),
            ),
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: progress.mistakes.isNotEmpty,
              label: Text('${progress.mistakes.length}'),
              child: const Icon(Icons.error_outline),
            ),
            tooltip: 'أخطائي',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => MistakesScreen(branch: _branch)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<Branch>(
              segments: [
                for (final b in Branch.values)
                  ButtonSegment(value: b, label: Text(b.label)),
              ],
              selected: {_branch},
              onSelectionChanged: (s) {
                setState(() => _branch = s.first);
                ref.read(progressProvider.notifier).setBranch(s.first.assetKey);
              },
            ),
          ),
          Expanded(
            child: dataAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('تعذّر تحميل البيانات: $e')),
              data: (data) => ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '${data.subjects.length} مواد · ${data.totalQuestions} سؤالًا',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  for (final subject in data.subjects)
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                            child: Icon(Icons.menu_book_outlined)),
                        title: Text(subject.name),
                        subtitle: Text(
                            '${subject.questionsCount} سؤالًا · دورات ${subject.examQuestionsCount}'),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryTreeScreen(
                              branch: _branch,
                              node: subject,
                              path: [subject.name],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
