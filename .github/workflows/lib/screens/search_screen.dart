import 'package:flutter/material.dart';

import '../models/nannool_models.dart';
import '../state/app_state.dart';
import 'reader_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  int? _selectedIyalId;
  List<SearchHit> _hits = const [];
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSearch(String raw) {
    final results = widget.appState.contentDb.search(raw, iyalId: _selectedIyalId);
    setState(() {
      _query = raw.trim();
      _hits = results;
    });
  }

  String _sourceLabel(String src) => switch (src) {
        'number' => 'எண்',
        'sutra' => 'நூற்பா',
        'gloss' => 'எளிய தமிழ்',
        _ => 'காண்டிகை',
      };

  @override
  Widget build(BuildContext context) {
    final iyals = widget.appState.contentDb.getIyals();

    return Scaffold(
      appBar: AppBar(title: const Text('தேடல்')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchBar(
              controller: _controller,
              hintText: 'தமிழ்ச் சொல் அல்லது நூற்பா எண் (1–462)…',
              leading: const Icon(Icons.search),
              trailing: [
                if (_controller.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'அழி',
                    onPressed: () {
                      _controller.clear();
                      _runSearch('');
                    },
                  ),
              ],
              onChanged: _runSearch,
              onSubmitted: _runSearch,
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: const Text('அனைத்தும்'),
                    selected: _selectedIyalId == null,
                    onSelected: (_) {
                      setState(() => _selectedIyalId = null);
                      _runSearch(_controller.text);
                    },
                  ),
                ),
                for (final iyal in iyals)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(iyal.title),
                      selected: _selectedIyalId == iyal.id,
                      onSelected: (_) {
                        setState(() {
                          _selectedIyalId = _selectedIyalId == iyal.id ? null : iyal.id;
                        });
                        _runSearch(_controller.text);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _query.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'எ.கா: 162, உடம்படுமெய், பகுபதம், பத',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : _hits.isEmpty
                    ? const Center(child: Text('பொருத்தம் எதுவும் கிடைக்கவில்லை.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: _hits.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final hit = _hits[idx];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text('${hit.sutraNo}', style: const TextStyle(fontSize: 12)),
                              ),
                              title: Text('${hit.iyalTitle} · ${_sourceLabel(hit.matchSource)}'),
                              subtitle: Text(
                                hit.snippet,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ReaderScreen(
                                      appState: widget.appState,
                                      sutraNo: hit.sutraNo,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
