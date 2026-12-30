import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/html_text.dart';
import '../../data/models.dart';
import '../../data/progress_store.dart';

/// نص غني بمقاطع غامقة، باتجاه يطابق لغة السؤال.
class RichHtmlText extends StatelessWidget {
  const RichHtmlText(this.html, {super.key, this.ltr = false, this.style});

  final String? html;
  final bool ltr;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final segments = richSegments(html);
    return Directionality(
      textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
      child: Text.rich(
        TextSpan(
          style: style ?? Theme.of(context).textTheme.bodyLarge,
          children: [
            for (final s in segments)
              TextSpan(
                text: s.text,
                style: s.bold
                    ? const TextStyle(fontWeight: FontWeight.bold)
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// QuestionSessionScreen عندهم: جرّب أولًا ثم اقرأ الشرح،
/// إظهار الإجابة لأسئلة REVEAL، واختيار لأسئلة CHOOSE_*.
class QuestionSessionScreen extends ConsumerStatefulWidget {
  const QuestionSessionScreen({
    super.key,
    required this.title,
    required this.questions,
    this.passages = const [],
  });

  final String title;
  final List<Question> questions;
  final List<Passage> passages;

  @override
  ConsumerState<QuestionSessionScreen> createState() =>
      _QuestionSessionScreenState();
}

class _QuestionSessionScreenState
    extends ConsumerState<QuestionSessionScreen> {
  int _index = 0;
  int? _chosen;
  bool _revealed = false;

  Question get _q => widget.questions[_index];

  void _go(int delta) {
    setState(() {
      _index = (_index + delta).clamp(0, widget.questions.length - 1);
      _chosen = null;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _q;
    final progress = ref.watch(progressProvider);
    final isFav = progress.favorites.contains(q.id);
    final passage = q.passageId == null
        ? null
        : widget.passages.where((p) => p.id == q.passageId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.star : Icons.star_outline),
            tooltip: 'المفضلة',
            onPressed: () =>
                ref.read(progressProvider.notifier).toggleFavorite(q.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
              value: (_index + 1) / widget.questions.length),
          const SizedBox(height: 8),
          Text('السؤال ${_index + 1} من ${widget.questions.length}'
              '${q.sessions.isNotEmpty ? ' · دورة ${q.sessions.join('، ')}' : ''}'),
          if (q.style == QuestionStyle.chooseIncorrect)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Chip(
                avatar: Icon(Icons.warning_amber, size: 18),
                label: Text('اختر الإجابة الخاطئة'),
              ),
            ),
          const SizedBox(height: 12),
          if (passage != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (passage.title != null)
                      Text(passage.title!,
                          style: Theme.of(context).textTheme.titleMedium),
                    for (final p in passage.paragraphs)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: RichHtmlText(p.html, ltr: passage.ltr),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          RichHtmlText(q.title,
              ltr: q.ltr,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (q.isChoice)
            for (var i = 0; i < q.answers.length; i++)
              Card(
                color: _chosen == null
                    ? null
                    : q.answers[i].correct
                        ? Colors.green.withValues(alpha: 0.15)
                        : i == _chosen
                            ? Colors.red.withValues(alpha: 0.15)
                            : null,
                child: ListTile(
                  title: RichHtmlText(q.answers[i].title, ltr: q.ltr),
                  trailing: _chosen == null
                      ? null
                      : q.answers[i].correct
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : i == _chosen
                              ? const Icon(Icons.cancel, color: Colors.red)
                              : null,
                  onTap: _chosen == null
                      ? () {
                          setState(() => _chosen = i);
                          ref.read(progressProvider.notifier).recordAnswer(
                              q.id,
                              correct: q.answers[i].correct);
                        }
                      : null,
                ),
              )
          else
            FilledButton.tonalIcon(
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('إظهار الإجابة'),
              onPressed: _revealed
                  ? null
                  : () {
                      setState(() => _revealed = true);
                      ref
                          .read(progressProvider.notifier)
                          .recordAnswer(q.id, correct: true);
                    },
            ),
          if ((_chosen != null || _revealed) &&
              (q.description?.isNotEmpty ?? false)) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الشرح',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    RichHtmlText(q.description, ltr: q.ltr),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.arrow_forward),
                label: const Text('السابق'),
                onPressed: _index > 0 ? () => _go(-1) : null,
              ),
              FilledButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('التالي'),
                onPressed:
                    _index < widget.questions.length - 1 ? () => _go(1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
