import 'package:flutter/material.dart';

import '../models/nannool_models.dart';
import '../state/app_state.dart';
import 'reader_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.appState, this.iyalId});

  final AppState appState;
  final int? iyalId;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _idx = 0;
  int _score = 0;
  String? _selected;

  @override
  void initState() {
    super.initState();
    _questions = widget.appState.contentDb.getQuizQuestions(
      iyalId: widget.iyalId,
      limit: 10,
    );
  }

  void _selectOption(String opt) {
    if (_selected != null) return;
    final q = _questions[_idx];
    final isCorrect = opt == q.answer;
    if (isCorrect) {
      _score++;
    } else {
      widget.appState.addMissedQuestionToRevision(q.id);
    }
    setState(() => _selected = opt);
  }

  void _next() {
    setState(() {
      _idx++;
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('வினாடி வினா')),
        body: const Center(child: Text('இந்த இயலுக்கு இன்னும் வினாக்கள் சேர்க்கப்படவில்லை.')),
      );
    }

    if (_idx >= _questions.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('முடிவு')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'மதிப்பெண்: $_score / ${_questions.length}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'தவறாகப் பதிலளித்த வினாக்கள் திருப்புதல் பெட்டி 1 இல் சேர்க்கப்பட்டுள்ளன.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('முடித்துத் திரும்பு'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = _questions[_idx];
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('வினா ${_idx + 1} / ${_questions.length}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(value: (_idx + 1) / _questions.length),
          const SizedBox(height: 20),
          Text(q.stem, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          for (final opt in q.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  alignment: Alignment.centerLeft,
                  backgroundColor: _selected == null
                      ? null
                      : opt == q.answer
                          ? Colors.green.withValues(alpha: 0.16)
                          : opt == _selected
                              ? cs.errorContainer
                              : null,
                ),
                onPressed: () => _selectOption(opt),
                child: Text(opt),
              ),
            ),
          if (_selected != null) ...[
            const SizedBox(height: 12),
            Card(
              color: _selected == q.answer
                  ? Colors.green.withValues(alpha: 0.12)
                  : cs.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selected == q.answer ? 'சரி!' : 'தவறு — சரியான விடை: ${q.answer}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(q.explanation),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              appState: widget.appState,
                              sutraNo: q.sutraNo,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.menu_book),
                      label: Text('நூற்பா ${q.sutraNo} திற'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _next,
              child: Text(_idx + 1 < _questions.length ? 'அடுத்த வினா' : 'முடிவைப் பார்'),
            ),
          ],
        ],
      ),
    );
  }
}
