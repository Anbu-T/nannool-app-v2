import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'punarchi_screen.dart';
import 'quiz_screen.dart';
import 'revision_screen.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final due = appState.dueCards.length;
        final counts = appState.boxCounts;

        return Scaffold(
          appBar: AppBar(title: const Text('பயிற்சி மற்றும் திருப்புதல்')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.quiz_outlined)),
                  title: const Text('அத்தியாய வினாடி வினா'),
                  subtitle: const Text('பொருள், நூற்பா, எடுத்துக்காட்டு அடிப்படையில் 10 வினாக்கள்'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => QuizScreen(appState: appState)),
                    );
                  },
                ),
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.join_inner)),
                  title: const Text('புணர்ச்சிப் பயிற்சி'),
                  subtitle: const Text('நிலைமொழி + வருமொழி சேர்த்தல், வகை மற்றும் நூற்பா'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => PunarchiScreen(appState: appState)),
                    );
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('$due', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  title: const Text('லீட்னர் திருப்புதல் (Leitner)'),
                  subtitle: Text(
                    due > 0
                        ? 'இன்று திருப்புவதற்கு $due அட்டைகள் உள்ளன'
                        : 'இன்று நிலுவையில் உள்ள அட்டைகள் இல்லை',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => RevisionScreen(appState: appState)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'பெட்டிகள் (1, 3, 7, 16, 35 நாட்கள்)',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var box = 1; box <= 5; box++)
                    Expanded(
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            children: [
                              Text('பெட்டி $box', style: Theme.of(context).textTheme.labelSmall),
                              const SizedBox(height: 4),
                              Text(
                                '${counts[box] ?? 0}',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
