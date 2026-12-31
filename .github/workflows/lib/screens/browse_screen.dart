import 'package:flutter/material.dart';

import '../models/nannool_models.dart';
import '../state/app_state.dart';
import 'jump_dialog.dart';
import 'reader_screen.dart';

class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key, required this.appState});

  final AppState appState;

  Future<void> _openJump(BuildContext context) async {
    final numVal = await JumpDialog.show(context);
    if (numVal != null && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReaderScreen(appState: appState, sutraNo: numVal),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = appState.contentDb;
    final frontMatter = db.getFrontMatter();
    final adhikarams = db.getSections(level: 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('நன்னூல்'),
        actions: [
          Semantics(
            button: true,
            label: 'நூற்பா எண்ணுக்குத் தாவு',
            child: IconButton(
              icon: const Icon(Icons.dialpad),
              tooltip: '1–462 எண்ணுக்குச் செல்க',
              onPressed: () => _openJump(context),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (frontMatter != null)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(Icons.auto_stories_outlined),
                title: Text(frontMatter.title),
                subtitle: Text(
                  frontMatter.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(frontMatter.title),
                      content: Text(frontMatter.body),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('மூடு'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          for (final adh in adhikarams)
            _AdhikaramCard(appState: appState, adhikaram: adh),
        ],
      ),
    );
  }
}

class _AdhikaramCard extends StatelessWidget {
  const _AdhikaramCard({required this.appState, required this.adhikaram});

  final AppState appState;
  final SectionItem adhikaram;

  @override
  Widget build(BuildContext context) {
    final iyals = appState.contentDb.getSections(parentId: adhikaram.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        initiallyExpanded: adhikaram.id == 2, // எழுத்ததிகாரம் expanded by default
        shape: const Border(),
        title: Text(
          adhikaram.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text('நூற்பா ${adhikaram.firstNo}–${adhikaram.lastNo} (${adhikaram.count})'),
        children: [
          for (final iyal in iyals)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
              title: Text(iyal.title),
              subtitle: Text('நூற்பா ${iyal.firstNo}–${iyal.lastNo} · ${iyal.count} நூற்பாக்கள்'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => IyalSutrasScreen(
                      appState: appState,
                      adhikaram: adhikaram,
                      iyal: iyal,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class IyalSutrasScreen extends StatelessWidget {
  const IyalSutrasScreen({
    super.key,
    required this.appState,
    required this.adhikaram,
    required this.iyal,
  });

  final AppState appState;
  final SectionItem adhikaram;
  final SectionItem iyal;

  @override
  Widget build(BuildContext context) {
    final topics = appState.contentDb.getSections(parentId: iyal.id);
    final topicById = {for (final t in topics) t.id: t};
    final sutras = appState.contentDb.getSutrasInRange(iyal.firstNo, iyal.lastNo);

    return Scaffold(
      appBar: AppBar(
        title: Text(iyal.title),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              '${adhikaram.title}  ›  ${iyal.title} (${iyal.firstNo}–${iyal.lastNo})',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              itemCount: sutras.length,
              itemBuilder: (context, idx) {
                final s = sutras[idx];
                final topic = topicById[s.sectionId];
                final prevTopicId = idx > 0 ? sutras[idx - 1].sectionId : null;
                final showTopicHeader = topic != null && topic.id != prevTopicId;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showTopicHeader)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 14, 8, 6),
                        child: Text(
                          topic.title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      leading: CircleAvatar(
                        radius: 18,
                        child: Text(
                          '${s.no}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                      title: Text(
                        s.isReviewed ? s.textPrinted : 'நூற்பா ${s.no}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: s.isReviewed
                          ? null
                          : const Text('விரைவில்'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              appState: appState,
                              sutraNo: s.no,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
