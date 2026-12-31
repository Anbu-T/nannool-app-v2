import 'package:flutter/material.dart';

import '../models/nannool_models.dart';
import '../state/app_state.dart';
import 'reader_screen.dart';

class PunarchiScreen extends StatefulWidget {
  const PunarchiScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<PunarchiScreen> createState() => _PunarchiScreenState();
}

class _PunarchiScreenState extends State<PunarchiScreen> {
  static const List<String> _changeTypes = ['இயல்பு', 'தோன்றல்', 'திரிதல்', 'கெடுதல்'];

  late List<PunarchiExample> _examples;
  int _idx = 0;
  final TextEditingController _resultController = TextEditingController();
  String? _selectedChange;
  bool _checked = false;
  bool _resultOk = false;
  bool _changeOk = false;

  @override
  void initState() {
    super.initState();
    _examples = widget.appState.contentDb.getAllExamples();
  }

  @override
  void dispose() {
    _resultController.dispose();
    super.dispose();
  }

  void _checkAnswer(PunarchiExample ex) {
    final userRes = _resultController.text.trim();
    final resOk = ex.results.contains(userRes);
    final chOk = _selectedChange == ex.change;
    setState(() {
      _checked = true;
      _resultOk = resOk;
      _changeOk = chOk;
    });
  }

  void _next() {
    setState(() {
      _idx = (_idx + 1) % _examples.length;
      _resultController.clear();
      _selectedChange = null;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_examples.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('புணர்ச்சிப் பயிற்சி')),
        body: const Center(child: Text('புணர்ச்சி எடுத்துக்காட்டுகள் விரைவில் சேர்க்கப்படும்.')),
      );
    }

    final ex = _examples[_idx];
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('புணர்ச்சிப் பயிற்சி (${_idx + 1}/${_examples.length})')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                '${ex.firstWord}  +  ${ex.nextWord}  =  ?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _resultController,
            enabled: !_checked,
            decoration: const InputDecoration(
              labelText: 'புணர்ந்த சொல்',
              hintText: 'எ.கா: மணியழகு',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text('மாற்ற வகை:', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ch in _changeTypes)
                ChoiceChip(
                  label: Text(ch),
                  selected: _selectedChange == ch,
                  onSelected: _checked ? null : (_) => setState(() => _selectedChange = ch),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (!_checked)
            FilledButton(
              onPressed: _selectedChange == null ? null : () => _checkAnswer(ex),
              child: const Text('சரிபார்'),
            )
          else ...[
            Card(
              color: (_resultOk && _changeOk)
                  ? Colors.green.withValues(alpha: 0.14)
                  : cs.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (_resultOk && _changeOk) ? 'மிக நன்று! அனைத்தும் சரி.' : 'விடை சரிபார்ப்பு:',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text('சரியான சொல்: ${ex.results.join(' அல்லது ')}'),
                    Text('மாற்ற வகை: ${ex.change}'),
                    if (ex.note.isNotEmpty) Text('குறிப்பு: ${ex.note}'),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              appState: widget.appState,
                              sutraNo: ex.sutraNo,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.menu_book),
                      label: Text('ஆளும் நூற்பா ${ex.sutraNo}'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _next,
              child: const Text('அடுத்த பயிற்சி'),
            ),
          ],
        ],
      ),
    );
  }
}
