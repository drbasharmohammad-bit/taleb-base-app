import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/progress_store.dart';
import '../session/question_session_screen.dart';

/// ExamTakingScreen + ExamResultScreen عندهم: امتحان درس موقوت،
/// أجب عن جميع الأسئلة أولًا ثم النتيجة ومراجعة الأخطاء.
class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key, required this.title, required this.questions});

  final String title;
  final List<Question> questions;

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  late final List<Question> _qs;
  final _chosen = <int, int>{};
  int _index = 0;
  int _secondsLeft = 0;
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _qs = [...widget.questions]..shuffle();
    if (_qs.length > 25) _qs.removeRange(25, _qs.length);
    _secondsLeft = _qs.length * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 0) {
        _finish();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _score => _qs
      .where((q) =>
          _chosen[q.id] != null && q.answers[_chosen[q.id]!].correct)
      .length;

  void _finish() {
    _timer?.cancel();
    for (final q in _qs) {
      final c = _chosen[q.id];
      ref.read(progressProvider.notifier).recordAnswer(q.id,
          correct: c != null && q.answers[c].correct);
    }
    setState(() => _finished = true);
  }

  String get _clock =>
      '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(_secondsLeft % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (_qs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('امتحان الدرس — ${widget.title}')),
        body: const Center(
            child: Text('لا أسئلة اختيار في هذا الدرس لامتحان موقوت')),
      );
    }
    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('النتيجة')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Text('$_score / ${_qs.length}',
                  style: Theme.of(context).textTheme.displayMedium),
            ),
            const SizedBox(height: 8),
            const Center(child: Text('مراجعة الإجابات')),
            const SizedBox(height: 16),
            for (final q in _qs)
              Card(
                child: ListTile(
                  leading: Icon(
                    _chosen[q.id] != null &&
                            q.answers[_chosen[q.id]!].correct
                        ? Icons.check_circle
                        : Icons.cancel,
                    color: _chosen[q.id] != null &&
                            q.answers[_chosen[q.id]!].correct
                        ? Colors.green
                        : Colors.red,
                  ),
                  title: RichHtmlText(q.title, ltr: q.ltr),
                  subtitle: Text(
                      'الصواب: ${q.correctIndex >= 0 ? q.answers[q.correctIndex].title : '—'}'),
                ),
              ),
          ],
        ),
      );
    }
    final q = _qs[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('امتحان الدرس — ${widget.title}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text(_clock)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(value: (_index + 1) / _qs.length),
          const SizedBox(height: 8),
          Text('السؤال ${_index + 1} من ${_qs.length}'),
          const SizedBox(height: 12),
          RichHtmlText(q.title,
              ltr: q.ltr, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          for (var i = 0; i < q.answers.length; i++)
            Card(
              color: _chosen[q.id] == i
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              child: ListTile(
                title: RichHtmlText(q.answers[i].title, ltr: q.ltr),
                onTap: () => setState(() => _chosen[q.id] = i),
              ),
            ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed:
                    _index > 0 ? () => setState(() => _index--) : null,
                child: const Text('السابق'),
              ),
              if (_index < _qs.length - 1)
                FilledButton(
                  onPressed: () => setState(() => _index++),
                  child: const Text('التالي'),
                )
              else
                FilledButton(
                  onPressed: _finish,
                  child: const Text('إنهاء الامتحان'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
