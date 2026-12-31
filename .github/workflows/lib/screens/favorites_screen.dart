import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'reader_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final favs = appState.favorites;
        return Scaffold(
          appBar: AppBar(title: const Text('பிடித்தவை')),
          body: favs.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'இன்னும் எந்த நூற்பாவும் சேமிக்கப்படவில்லை. '
                      'வாசிக்கும்போது நட்சத்திரப் பொத்தானை அழுத்தினால் இங்கே சேமிக்கப்படும்.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: favs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final fav = favs[idx];
                    final detail = appState.contentDb.getSutraDetail(fav.sutraNo);
                    final preview = detail?.sutra.isReviewed == true
                        ? detail!.sutra.textPrinted
                        : 'நூற்பா ${fav.sutraNo}';
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text('${fav.sutraNo}', style: const TextStyle(fontSize: 12)),
                        ),
                        title: Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: fav.note.isNotEmpty
                            ? Text(fav.note, maxLines: 2, overflow: TextOverflow.ellipsis)
                            : null,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'நீக்கு',
                          onPressed: () => appState.toggleFavorite(fav.sutraNo),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReaderScreen(
                                appState: appState,
                                sutraNo: fav.sutraNo,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
