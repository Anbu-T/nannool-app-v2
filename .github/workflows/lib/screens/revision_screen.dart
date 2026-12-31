import 'package:flutter/material.dart';

import '../models/nannool_models.dart';
import '../state/app_state.dart';
import 'reader_screen.dart';

class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
  bool _revealed = false;

  void _answer(ReviewCard card, bool correct) {
    widget.appState.recordReview(card, correct: correct);
    setState(() => _revealed = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final due = widget.appState.dueCards;
        if (due.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('திருப்புதல்')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'இன்று திருப்ப வேண்டிய அட்டைகள் இல்லை. '
                  'நூற்பாக்களை நட்சத்திரமிட்டாலோ வினாக்களில் தவறவிட்டாலோ அவை இங்கே வரும்.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final card = due.first;
        String prompt = '';
        String answer = '';
        int? sutraNo;

        if (card.kind == 'sutra') {
          sutraNo = card.itemId;
          final detail = widget.appState.contentDb.getSutraDetail(card.itemId);
          prompt = 'நூற்பா ${card.itemId} — இதன் பொருள் என்ன?';
          answer = detail?.modernGloss?.body ??
              detail?.kandikai?.body ??
              'விரைவில்';
        } else if (card.kind == 'question') {
          final q = widget.appState.contentDb.getQuestionById(card.itemId);
          if (q != null) {
            sutraNo = q.sutraNo;
            prompt = q.stem;
            answer = '${q.answer}\n\n${q.explanation}';
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('திருப்புதல் (${due.length} மீதி) · பெட்டி ${card.box}'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(prompt, style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
              const SizedBox(height: 16),
              if (!_revealed)
                FilledButton(
                  onPressed: () => setState(() => _revealed = true),
                  child: const Text('விடையைக் காட்டு'),
                )
              else ...[
                Card(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(answer, style: Theme.of(context).textTheme.bodyLarge),
                  ),
                ),
                if (sutraNo != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              appState: widget.appState,
                              sutraNo: sutraNo!,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.menu_book),
                      label: Text('நூற்பா $sutraNo திற'),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _answer(card, false),
                        child: const Text('மறந்துவிட்டது (பெட்டி 1)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _answer(card, true),
                        child: Text(card.box < 5 ? 'நினைவுள்ளது (பெட்டி ${card.box + 1})' : 'நினைவுள்ளது'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
