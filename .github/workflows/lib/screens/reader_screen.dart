import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/nannool_models.dart';
import '../state/app_state.dart';
import 'jump_dialog.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.appState,
    required this.sutraNo,
  });

  final AppState appState;
  final int sutraNo;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late int _currentNo;
  GlossSpan? _selectedSpan;

  static const String _creditLine =
      'மூலம்: பவணந்தி முனிவர். காண்டிகையுரை: ஆறுமுக நாவலர். '
      'மின்பதிப்பு: தமிழ் இணையக் கல்விக்கழகம், அனுமதியுடன் (வரைவு).';

  @override
  void initState() {
    super.initState();
    _currentNo = widget.sutraNo;
  }

  void _goTo(int no) {
    if (no < 1 || no > 462) return;
    setState(() {
      _currentNo = no;
      _selectedSpan = null;
    });
  }

  Future<void> _reportMistake() async {
    final version = widget.appState.contentVersion;
    final uri = Uri(
      scheme: 'mailto',
      path: 'feedback@example.com',
      queryParameters: {
        'subject': 'நன்னூல் பிழை தெரிவிப்பு — நூற்பா $_currentNo',
        'body': 'நூற்பா எண்: $_currentNo\nபதிப்பு (content version): $version\n\nபிழை விவரம்:\n',
      },
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('மின்னஞ்சல் செயலியைத் திறக்க முடியவில்லை.')),
      );
    }
  }

  Future<void> _editFavoriteNote() async {
    final existing = widget.appState.favoriteFor(_currentNo);
    final controller = TextEditingController(text: existing?.note ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('நூற்பா $_currentNo — குறிப்பு'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'உங்கள் சொந்தக் குறிப்பை எழுதுங்கள்…',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          if (existing != null)
            TextButton(
              onPressed: () {
                widget.appState.toggleFavorite(_currentNo);
                Navigator.of(ctx).pop();
              },
              child: const Text('நீக்கு'),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ரத்து'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('சேமி'),
          ),
        ],
      ),
    );
    if (saved != null) {
      widget.appState.saveFavoriteNote(_currentNo, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.appState.contentDb.getSutraDetail(_currentNo);
    if (detail == null) {
      return Scaffold(
        appBar: AppBar(title: Text('நூற்பா $_currentNo')),
        body: const Center(child: Text('நூற்பா கிடைக்கவில்லை.')),
      );
    }

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final isFav = widget.appState.isFavorite(_currentNo);
        final isWide = MediaQuery.of(context).size.width >= 760;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text('நூற்பா $_currentNo'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.dialpad),
                  tooltip: '1–462 எண்ணுக்குச் செல்க',
                  onPressed: () async {
                    final n = await JumpDialog.show(context);
                    if (n != null) _goTo(n);
                  },
                ),
                IconButton(
                  icon: Icon(isFav ? Icons.star : Icons.star_outline),
                  tooltip: isFav ? 'பிடித்தவையில் உள்ளது (குறிப்பு)' : 'பிடித்தவையில் சேர்',
                  onPressed: _editFavoriteNote,
                ),
                IconButton(
                  icon: const Icon(Icons.flag_outlined),
                  tooltip: 'பிழை தெரிவிக்க',
                  onPressed: _reportMistake,
                ),
              ],
            ),
            body: isWide
                ? Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: _buildSutraHeader(context, detail),
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        flex: 6,
                        child: _buildCommentaryTabs(context, detail),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: _buildSutraHeader(context, detail),
                      ),
                      Expanded(child: _buildCommentaryTabs(context, detail)),
                    ],
                  ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: _currentNo > 1 ? () => _goTo(_currentNo - 1) : null,
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('முந்தையது'),
                    ),
                    Text(
                      '$_currentNo / 462',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    TextButton.icon(
                      onPressed: _currentNo < 462 ? () => _goTo(_currentNo + 1) : null,
                      icon: const Icon(Icons.chevron_right),
                      label: const Text('அடுத்தது'),
                      iconAlignment: IconAlignment.end,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSutraHeader(BuildContext context, SutraDetail detail) {
    final cs = Theme.of(context).colorScheme;
    final showSplit = widget.appState.showWordSplit;
    final sutra = detail.sutra;
    final breadcrumbText = detail.breadcrumbs.map((b) => b.title).join(' › ');
    final displayText = !sutra.isReviewed
        ? 'விரைவில்'
        : (showSplit && sutra.textSplit.isNotEmpty ? sutra.textSplit : sutra.textPrinted);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              breadcrumbText,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.primary),
            ),
            const SizedBox(height: 10),
            SelectableText(
              displayText,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.7,
                  ),
            ),
            if (sutra.isReviewed && sutra.textSplit.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('மூலம்')),
                      ButtonSegment(value: true, label: Text('பதம் பிரித்தது')),
                    ],
                    selected: {showSplit},
                    onSelectionChanged: (s) => widget.appState.setShowWordSplit(s.first),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCommentaryTabs(BuildContext context, SutraDetail detail) {
    return Column(
      children: [
        const TabBar(
          tabs: [
            Tab(text: 'காண்டிகை'),
            Tab(text: 'எளிய தமிழ்'),
            Tab(text: 'எடுத்துக்காட்டு'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              _buildKandikaiTab(context, detail.kandikai),
              _buildModernGlossTab(context, detail.modernGloss),
              _buildExamplesTab(context, detail.examples),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKandikaiTab(BuildContext context, CommentaryItem? kandikai) {
    if (kandikai == null) {
      return const Center(child: Text('விரைவில்'));
    }
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          kandikai.body,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (kandikai.spans.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'தொடரைத் தொட்டுப் பொருள் அறிக:',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sp in kandikai.spans)
                ChoiceChip(
                  label: Text(
                    kandikai.body.substring(
                      sp.start.clamp(0, kandikai.body.length),
                      sp.end.clamp(0, kandikai.body.length),
                    ),
                  ),
                  selected: _selectedSpan?.seq == sp.seq,
                  onSelected: (_) => setState(() => _selectedSpan = sp),
                ),
            ],
          ),
          if (_selectedSpan != null) ...[
            const SizedBox(height: 12),
            Card(
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  _selectedSpan!.meaning,
                  style: TextStyle(color: cs.onPrimaryContainer, height: 1.55),
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 20),
        Text(
          _creditLine,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildModernGlossTab(BuildContext context, ModernGloss? gloss) {
    if (gloss == null) {
      return const Center(child: Text('விரைவில்'));
    }
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(gloss.body, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 16),
        Text(
          'எழுதியவர்: ${gloss.author} · சரிபார்த்தவர்: ${gloss.reviewer}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildExamplesTab(BuildContext context, List<PunarchiExample> examples) {
    if (examples.isEmpty) {
      return const Center(child: Text('விரைவில்'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: examples.length,
      itemBuilder: (context, idx) {
        final ex = examples[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${ex.firstWord} + ${ex.nextWord}  =  ${ex.results.join(' / ')}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(ex.change)),
                    if (ex.note.isNotEmpty) Chip(label: Text(ex.note)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
