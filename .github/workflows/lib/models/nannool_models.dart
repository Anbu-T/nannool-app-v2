import 'dart:convert';

class SectionItem {
  const SectionItem({
    required this.id,
    this.parentId,
    required this.level,
    required this.title,
    required this.orderNo,
    required this.firstNo,
    required this.lastNo,
  });

  final int id;
  final int? parentId;
  final int level; // 1=adhikaram, 2=iyal, 3=topic
  final String title;
  final int orderNo;
  final int firstNo;
  final int lastNo;

  int get count => lastNo - firstNo + 1;
}

class FrontMatter {
  const FrontMatter({required this.title, required this.body});
  final String title;
  final String body;
}

class SutraItem {
  const SutraItem({
    required this.no,
    required this.sectionId,
    required this.textPrinted,
    required this.textSplit,
    required this.sourceId,
    required this.status,
  });

  final int no;
  final int sectionId;
  final String textPrinted;
  final String textSplit;
  final int sourceId;
  final String status; // 'reviewed' | 'pending'

  bool get isReviewed => status == 'reviewed';
}

class GlossSpan {
  const GlossSpan({
    required this.seq,
    required this.start,
    required this.end,
    required this.meaning,
  });

  final int seq;
  final int start;
  final int end;
  final String meaning;
}

class CommentaryItem {
  const CommentaryItem({
    required this.id,
    required this.sutraNo,
    required this.kind,
    required this.body,
    required this.sourceId,
    this.spans = const [],
  });

  final int id;
  final int sutraNo;
  final String kind; // 'kandikai' | 'virutti'
  final String body;
  final int sourceId;
  final List<GlossSpan> spans;
}

class ModernGloss {
  const ModernGloss({
    required this.sutraNo,
    required this.body,
    required this.author,
    required this.reviewer,
    required this.version,
  });

  final int sutraNo;
  final String body;
  final String author;
  final String reviewer;
  final int version;
}

class PunarchiExample {
  const PunarchiExample({
    required this.id,
    required this.sutraNo,
    required this.firstWord,
    required this.nextWord,
    required this.results,
    required this.change,
    required this.note,
    required this.sourceId,
  });

  final int id;
  final int sutraNo;
  final String firstWord;
  final String nextWord;
  final List<String> results;
  final String change; // இயல்பு | தோன்றல் | திரிதல் | கெடுதல்
  final String note;
  final int sourceId;

  static List<String> decodeResults(String jsonStr) {
    final decoded = jsonDecode(jsonStr) as List<dynamic>;
    return decoded.map((e) => e.toString()).toList();
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.sutraNo,
    required this.type,
    required this.stem,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  final int id;
  final int sutraNo;
  final String type;
  final String stem;
  final List<String> options;
  final String answer;
  final String explanation;

  static List<String> decodeOptions(String jsonStr) {
    final decoded = jsonDecode(jsonStr) as List<dynamic>;
    return decoded.map((e) => e.toString()).toList();
  }
}

class SourceInfo {
  const SourceInfo({
    required this.id,
    required this.title,
    required this.author,
    required this.edition,
    required this.url,
    required this.licence,
    required this.permissionRef,
  });

  final int id;
  final String title;
  final String author;
  final String edition;
  final String url;
  final String licence;
  final String permissionRef;
}

class SutraDetail {
  const SutraDetail({
    required this.sutra,
    required this.breadcrumbs,
    this.kandikai,
    this.modernGloss,
    this.examples = const [],
  });

  final SutraItem sutra;
  final List<SectionItem> breadcrumbs;
  final CommentaryItem? kandikai;
  final ModernGloss? modernGloss;
  final List<PunarchiExample> examples;
}

class SearchHit {
  const SearchHit({
    required this.sutraNo,
    required this.iyalTitle,
    required this.snippet,
    required this.matchSource, // 'number' | 'sutra' | 'gloss' | 'commentary'
  });

  final int sutraNo;
  final String iyalTitle;
  final String snippet;
  final String matchSource;
}

class FavoriteItem {
  const FavoriteItem({
    required this.sutraNo,
    required this.note,
    required this.addedAt,
  });

  final int sutraNo;
  final String note;
  final String addedAt;
}

class ReviewCard {
  const ReviewCard({
    required this.id,
    required this.kind, // 'sutra' | 'question' | 'example'
    required this.itemId,
    required this.box, // 1..5
    required this.dueOn, // YYYY-MM-DD
  });

  final int id;
  final String kind;
  final int itemId;
  final int box;
  final String dueOn;
}
