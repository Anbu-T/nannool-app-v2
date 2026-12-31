import 'package:flutter/material.dart';

import '../state/app_state.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final sources = appState.contentDb.getSources();
    return Scaffold(
      appBar: AppBar(title: const Text('ஆதாரங்கள்')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('நூல் குறிப்பு (வரைவு)', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text(
                    'மூலம்: பவணந்தி முனிவர். காண்டிகையுரை: ஆறுமுக நாவலர். '
                    'மின்பதிப்பு: தமிழ் இணையக் கல்விக்கழகம், அனுமதியுடன்.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final src in sources)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(src.title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text('ஆசிரியர்: ${src.author}'),
                    Text('பதிப்பு: ${src.edition}'),
                    Text('உரிமம்: ${src.licence}'),
                    Text('அனுமதி நிலை: ${src.permissionRef}'),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('எழுத்துரு உரிமம்', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  const Text('Noto Sans Tamil & Noto Serif Tamil — SIL Open Font License 1.1'),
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
                  Text('தனியுரிமைக் கொள்கை', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  const Text(
                    'இந்தச் செயலி தனிப்பட்ட தரவுகளைச் சேகரிப்பதோ பகிர்வதோ இல்லை. '
                    'பிடித்தவை மற்றும் படிப்பு முன்னேற்றம் உங்கள் சாதனத்திலேயே சேமிக்கப்படுகின்றன. '
                    'கணக்குகள், விளம்பரங்கள் அல்லது பகுப்பாய்வு (analytics) எதுவும் இல்லை. '
                    'பிழைத் திருத்தத்திற்கு மின்னஞ்சல் அனுப்பினால், பதிலளிக்க மட்டுமே உங்கள் முகவரி பயன்படுத்தப்படும்.',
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
