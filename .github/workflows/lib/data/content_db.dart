import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../models/nannool_models.dart';
import 'tamil_text_utils.dart';

/// Read-only bundled corpus database (`content.db`).
/// Replaced on each content release while `user.db` stays untouched.
class ContentDatabase {
  ContentDatabase._(this._db);

  final Database _db;
  static const String _assetPath = 'assets/db/content.db';
  static const String _dbFileName = 'content.db';

  static Future<ContentDatabase> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, _dbFileName);
    final file = File(dbPath);

    // Copy bundled content.db on first run or when asset content changes.
    final data = await rootBundle.load(_assetPath);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final needsCopy = !await file.exists() || await file.length() != bytes.length;
    if (needsCopy) {
      await file.writeAsBytes(bytes, flush: true);
    }

    final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
    return ContentDatabase._(db);
  }

  void close() => _db.dispose();

  String get contentVersion {
    final rows = _db.select("SELECT value FROM meta WHERE key = 'content_version'");
    return rows.isEmpty ? 'unknown' : rows.first['value'] as String;
  }

  FrontMatter? getFrontMatter() {
    final rows = _db.select('SELECT title, body FROM front_matter ORDER BY id LIMIT 1');
    if (rows.isEmpty) return null;
    final r = rows.first;
    return FrontMatter(
      title: r['title'] as String,
      body: r['body'] as String,
    );
  }

  List<SectionItem> getSections({int? parentId, int? level}) {
    final where = <String>[];
    final args = <Object?>[];
    if (parentId != null) {
      where.add('parent_id = ?');
      args.add(parentId);
    }
    if (level != null) {
      where.add('level = ?');
      args.add(level);
    }
    final clause = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = _db.select(
      'SELECT id, parent_id, level, title, order_no, first_no, last_no '
      'FROM section $clause ORDER BY level, order_no',
      args,
    );
    return rows
        .map(
          (r) => SectionItem(
            id: r['id'] as int,
            parentId: r['parent_id'] as int?,
            level: r['level'] as int,
            title: r['title'] as String,
            orderNo: r['order_no'] as int,
            firstNo: r['first_no'] as int,
            lastNo: r['last_no'] as int,
          ),
        )
        .toList();
  }

  List<SectionItem> getIyals() => getSections(level: 2);

  List<SutraItem> getSutrasInRange(int firstNo, int lastNo) {
    final rows = _db.select(
      'SELECT no, section_id, text_printed, text_split, source_id, status '
      'FROM sutra WHERE no BETWEEN ? AND ? ORDER BY no',
      [firstNo, lastNo],
    );
    return rows.map(_mapSutra).toList();
  }

  SutraItem _mapSutra(Row r) => SutraItem(
        no: r['no'] as int,
        sectionId: r['section_id'] as int,
        textPrinted: r['text_printed'] as String,
        textSplit: r['text_split'] as String,
        sourceId: r['source_id'] as int,
        status: r['status'] as String,
      );

  List<SectionItem> _breadcrumbsForSection(int sectionId) {
    final chain = <SectionItem>[];
    int? current = sectionId;
    while (current != null) {
      final rows = _db.select(
        'SELECT id, parent_id, level, title, order_no, first_no, last_no '
        'FROM section WHERE id = ?',
        [current],
      );
      if (rows.isEmpty) break;
      final r = rows.first;
      final item = SectionItem(
        id: r['id'] as int,
        parentId: r['parent_id'] as int?,
        level: r['level'] as int,
        title: r['title'] as String,
        orderNo: r['order_no'] as int,
        firstNo: r['first_no'] as int,
        lastNo: r['last_no'] as int,
      );
      chain.insert(0, item);
      current = item.parentId;
    }
    return chain;
  }

  SutraDetail? getSutraDetail(int no) {
    final sRows = _db.select(
      'SELECT no, section_id, text_printed, text_split, source_id, status '
      'FROM sutra WHERE no = ?',
      [no],
    );
    if (sRows.isEmpty) return null;
    final sutra = _mapSutra(sRows.first);
    final breadcrumbs = _breadcrumbsForSection(sutra.sectionId);

    CommentaryItem? kandikai;
    final cRows = _db.select(
      "SELECT id, sutra_no, kind, body, source_id FROM commentary WHERE sutra_no = ? AND kind = 'kandikai' LIMIT 1",
      [no],
    );
    if (cRows.isNotEmpty) {
      final c = cRows.first;
      final cid = c['id'] as int;
      final spRows = _db.select(
        'SELECT seq, start, end, meaning FROM gloss_span WHERE commentary_id = ? ORDER BY seq',
        [cid],
      );
      final spans = spRows
          .map(
            (r) => GlossSpan(
              seq: r['seq'] as int,
              start: r['start'] as int,
              end: r['end'] as int,
              meaning: r['meaning'] as String,
            ),
          )
          .toList();
      kandikai = CommentaryItem(
        id: cid,
        sutraNo: c['sutra_no'] as int,
        kind: c['kind'] as String,
        body: c['body'] as String,
        sourceId: c['source_id'] as int,
        spans: spans,
      );
    }

    ModernGloss? modernGloss;
    final mgRows = _db.select(
      'SELECT sutra_no, body, author, reviewer, version FROM modern_gloss WHERE sutra_no = ?',
      [no],
    );
    if (mgRows.isNotEmpty) {
      final mg = mgRows.first;
      modernGloss = ModernGloss(
        sutraNo: mg['sutra_no'] as int,
        body: mg['body'] as String,
        author: mg['author'] as String,
        reviewer: mg['reviewer'] as String,
        version: mg['version'] as int,
      );
    }

    final exRows = _db.select(
      'SELECT id, sutra_no, first_word, next_word, results, change, note, source_id '
      'FROM example WHERE sutra_no = ? ORDER BY id',
      [no],
    );
    final examples = exRows.map(_mapExample).toList();

    return SutraDetail(
      sutra: sutra,
      breadcrumbs: breadcrumbs,
      kandikai: kandikai,
      modernGloss: modernGloss,
      examples: examples,
    );
  }

  PunarchiExample _mapExample(Row r) => PunarchiExample(
        id: r['id'] as int,
        sutraNo: r['sutra_no'] as int,
        firstWord: r['first_word'] as String,
        nextWord: r['next_word'] as String,
        results: PunarchiExample.decodeResults(r['results'] as String),
        change: r['change'] as String,
        note: r['note'] as String,
        sourceId: r['source_id'] as int,
      );

  List<PunarchiExample> getAllExamples() {
    final rows = _db.select(
      'SELECT id, sutra_no, first_word, next_word, results, change, note, source_id '
      'FROM example ORDER BY sutra_no, id',
    );
    return rows.map(_mapExample).toList();
  }

  List<QuizQuestion> getQuizQuestions({int? iyalId, int limit = 10}) {
    final rows = iyalId == null
        ? _db.select(
            'SELECT id, sutra_no, type, stem, options, answer, explanation '
            'FROM question ORDER BY RANDOM() LIMIT ?',
            [limit],
          )
        : _db.select(
            'SELECT q.id, q.sutra_no, q.type, q.stem, q.options, q.answer, q.explanation '
            'FROM question q '
            'JOIN section sec ON sec.id = (SELECT section_id FROM sutra WHERE no = q.sutra_no) '
            'WHERE q.sutra_no BETWEEN (SELECT first_no FROM section WHERE id = ?) '
            'AND (SELECT last_no FROM section WHERE id = ?) '
            'ORDER BY RANDOM() LIMIT ?',
            [iyalId, iyalId, limit],
          );
    return rows
        .map(
          (r) => QuizQuestion(
            id: r['id'] as int,
            sutraNo: r['sutra_no'] as int,
            type: r['type'] as String,
            stem: r['stem'] as String,
            options: QuizQuestion.decodeOptions(r['options'] as String),
            answer: r['answer'] as String,
            explanation: r['explanation'] as String,
          ),
        )
        .toList();
  }

  QuizQuestion? getQuestionById(int id) {
    final rows = _db.select(
      'SELECT id, sutra_no, type, stem, options, answer, explanation FROM question WHERE id = ?',
      [id],
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return QuizQuestion(
      id: r['id'] as int,
      sutraNo: r['sutra_no'] as int,
      type: r['type'] as String,
      stem: r['stem'] as String,
      options: QuizQuestion.decodeOptions(r['options'] as String),
      answer: r['answer'] as String,
      explanation: r['explanation'] as String,
    );
  }

  List<SourceInfo> getSources() {
    final rows = _db.select(
      'SELECT id, title, author, edition, url, licence, permission_ref FROM source ORDER BY id',
    );
    return rows
        .map(
          (r) => SourceInfo(
            id: r['id'] as int,
            title: r['title'] as String,
            author: r['author'] as String,
            edition: r['edition'] as String,
            url: r['url'] as String,
            licence: r['licence'] as String,
            permissionRef: r['permission_ref'] as String,
          ),
        )
        .toList();
  }

  /// Tamil search matching specification section 5:
  /// 1. Exact sutra number first
  /// 2. NFC normalized + ZWJ stripped
  /// 3. FTS5 trigram for >= 3 code points, including space-stripped & pulli-trimmed
  /// 4. Fallback to LIKE for < 3 code points
  /// 5. Ranked: exact number -> sutra -> gloss -> commentary
  List<SearchHit> search(String rawQuery, {int? iyalId}) {
    final query = TamilTextUtils.normalize(rawQuery);
    if (query.isEmpty) return const [];

    final hits = <SearchHit>[];
    final seen = <int>{};
    final iyalTitles = {for (final i in getIyals()) i.id: i.title};

    // 1. Exact sutra number match first
    final numVal = TamilTextUtils.parseSutraNumber(query);
    if (numVal != null) {
      final detail = getSutraDetail(numVal);
      if (detail != null) {
        final iyal = detail.breadcrumbs.firstWhere(
          (b) => b.level == 2,
          orElse: () => detail.breadcrumbs.last,
        );
        if (iyalId == null || iyal.id == iyalId) {
          seen.add(numVal);
          hits.add(
            SearchHit(
              sutraNo: numVal,
              iyalTitle: iyal.title,
              snippet: detail.sutra.isReviewed
                  ? detail.sutra.textPrinted
                  : 'விரைவில் (நூற்பா $numVal)',
              matchSource: 'number',
            ),
          );
        }
      }
      if (query == numVal.toString()) return hits;
    }

    final compactQ = TamilTextUtils.compact(query);
    final noPulliQ = TamilTextUtils.stripFinalPulli(query);

    final List<Row> rows;
    if (TamilTextUtils.canUseTrigram(query)) {
      final phrase = TamilTextUtils.toFtsPhrase(query);
      final compactPhrase = TamilTextUtils.toFtsPhrase(compactQ);
      final noPulliPhrase = TamilTextUtils.toFtsPhrase(noPulliQ);
      final matchExpr = [
        phrase,
        if (compactQ != query) compactPhrase,
        if (noPulliQ != query && TamilTextUtils.canUseTrigram(noPulliQ)) noPulliPhrase,
      ].join(' OR ');

      final iyalClause = iyalId == null ? '' : 'AND iyal_id = ?';
      rows = _db.select(
        'SELECT sutra_no, iyal_id, text_sutra, text_split, text_gloss, text_commentary '
        'FROM search_index WHERE search_index MATCH ? $iyalClause LIMIT 50',
        [matchExpr, if (iyalId != null) iyalId],
      );
    } else {
      // Short query (< 3 code points): fallback to LIKE
      final like = '%$query%';
      final iyalClause = iyalId == null ? '' : 'AND iyal_id = ?';
      rows = _db.select(
        'SELECT sutra_no, iyal_id, text_sutra, text_split, text_gloss, text_commentary '
        'FROM search_index '
        'WHERE (text_sutra LIKE ? OR text_sutra_compact LIKE ? OR text_split LIKE ? OR text_gloss LIKE ? OR text_commentary LIKE ?) '
        '$iyalClause LIMIT 50',
        [like, like, like, like, like, if (iyalId != null) iyalId],
      );
    }

    final ranked = <({int rank, SearchHit hit})>[];
    for (final r in rows) {
      final sNo = r['sutra_no'] as int;
      if (seen.contains(sNo)) continue;
      seen.add(sNo);
      final iId = r['iyal_id'] as int;
      final sutraText = r['text_sutra'] as String;
      final splitText = r['text_split'] as String;
      final glossText = r['text_gloss'] as String;
      final commText = r['text_commentary'] as String;

      int rank = 3;
      String src = 'commentary';
      String snippet = commText;
      if (sutraText.contains(query) || splitText.contains(query) || TamilTextUtils.compact(splitText).contains(compactQ)) {
        rank = 1;
        src = 'sutra';
        snippet = splitText.isNotEmpty ? splitText : sutraText;
      } else if (glossText.contains(query)) {
        rank = 2;
        src = 'gloss';
        snippet = glossText;
      }
      if (snippet.length > 120) {
        snippet = '${snippet.substring(0, 120)}…';
      }
      ranked.add((
        rank: rank,
        hit: SearchHit(
          sutraNo: sNo,
          iyalTitle: iyalTitles[iId] ?? '',
          snippet: snippet,
          matchSource: src,
        ),
      ));
    }

    ranked.sort((a, b) {
      final c = a.rank.compareTo(b.rank);
      return c != 0 ? c : a.hit.sutraNo.compareTo(b.hit.sutraNo);
    });
    hits.addAll(ranked.map((e) => e.hit));
    return hits;
  }
}
