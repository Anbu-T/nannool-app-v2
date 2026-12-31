import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'credits_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final pct = (appState.textScale * 100).round();
        return Scaffold(
          appBar: AppBar(title: const Text('அமைப்புகள்')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('எழுத்து அளவு: $pct%', style: Theme.of(context).textTheme.titleMedium),
                      Slider(
                        value: appState.textScale,
                        min: 1.0,
                        max: 2.0,
                        divisions: 10,
                        label: '$pct%',
                        onChanged: appState.setTextScale,
                      ),
                      const Text('அகரம் முதல எழுத்தெல்லாம் — மாதிரி வரி'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('தோற்றம் (Theme)', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, label: Text('கணினி')),
                          ButtonSegment(value: ThemeMode.light, label: Text('வெளிச்சம்')),
                          ButtonSegment(value: ThemeMode.dark, label: Text('இருள்')),
                        ],
                        selected: {appState.themeMode},
                        onSelectionChanged: (s) => appState.setThemeMode(s.first),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: SwitchListTile(
                  title: const Text('பதம் பிரித்த வடிவத்தை இயல்பாகக் காட்டு'),
                  subtitle: const Text('வாசிப்பாளரில் மாற்றினால் இங்கேயும் சேமிக்கப்படும்'),
                  value: appState.showWordSplit,
                  onChanged: appState.setShowWordSplit,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('ஆதாரங்கள் மற்றும் தனியுரிமைக் கொள்கை'),
                  subtitle: Text('உள்ளடக்கப் பதிப்பு: ${appState.contentVersion}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CreditsScreen(appState: appState),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
