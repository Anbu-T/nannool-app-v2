import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../models/nannool_models.dart';

/// Persistent local user database (`user.db`).
/// Never overwritten during app or content releases.
class UserDatabase {
  UserDatabase._(this._db);

  final Database _db;
  static const String _dbFileName = 'user.db';

  /// Leitner box intervals (in days) per specification section 4.
  static const List<int> leitnerDays = [1, 3, 7, 16, 35];

  static Future<UserDatabase> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, _dbFileName);
    final db = sqlite3.open(dbPath);
    db.execute('''
      CREATE TABLE IF NOT EXISTS favorite (
        sutra_no INTEGER PRIMARY KEY,
        note TEXT NOT NULL DEFAULT '',
        added_at TEXT NOT NULL
      );
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS review_card (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kind TEXT NOT NULL,
        item_id INTEGER NOT NULL,
        box INTEGER NOT NULL DEFAULT 1,
        due_on TEXT NOT NULL,
        UNIQUE(kind, item_id)
      );
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS review_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_id INTEGER NOT NULL,
        answered_at TEXT NOT NULL,
        correct INTEGER NOT NULL,
        FOREIGN KEY (card_id) REFERENCES review_card(id)
      );
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS setting (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      );
    ''');
    return UserDatabase._(db);
  }

  void close() => _db.dispose();

  String _todayIso() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  String _addDaysIso(int days) {
    final dt = DateTime.now().add(Duration(days: days));
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  // --- Settings ---
  String? getSetting(String key) {
    final rows = _db.select('SELECT value FROM setting WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  void setSetting(String key, String value) {
    _db.execute(
      'INSERT INTO setting(key, value) VALUES (?, ?) '
      'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
      [key, value],
    );
  }

  // --- Favorites ---
  List<FavoriteItem> getFavorites() {
    final rows = _db.select(
      'SELECT sutra_no, note, added_at FROM favorite ORDER BY sutra_no',
    );
    return rows
        .map(
          (r) => FavoriteItem(
            sutraNo: r['sutra_no'] as int,
            note: r['note'] as String,
            addedAt: r['added_at'] as String,
          ),
        )
        .toList();
  }

  FavoriteItem? getFavorite(int sutraNo) {
    final rows = _db.select(
      'SELECT sutra_no, note, added_at FROM favorite WHERE sutra_no = ?',
      [sutraNo],
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return FavoriteItem(
      sutraNo: r['sutra_no'] as int,
      note: r['note'] as String,
      addedAt: r['added_at'] as String,
    );
  }

  void saveFavorite(int sutraNo, {String note = ''}) {
    final now = DateTime.now().toIso8601String();
    _db.execute(
      'INSERT INTO favorite(sutra_no, note, added_at) VALUES (?, ?, ?) '
      'ON CONFLICT(sutra_no) DO UPDATE SET note = excluded.note',
      [sutraNo, note, now],
    );
    // Starred sutras automatically join the Leitner revision list.
    ensureReviewCard(kind: 'sutra', itemId: sutraNo);
  }

  void removeFavorite(int sutraNo) {
    _db.execute('DELETE FROM favorite WHERE sutra_no = ?', [sutraNo]);
  }

  // --- Leitner Review Cards & Logs ---
  void ensureReviewCard({required String kind, required int itemId, bool resetToBox1 = false}) {
    final today = _todayIso();
    final existing = _db.select(
      'SELECT id FROM review_card WHERE kind = ? AND item_id = ?',
      [kind, itemId],
    );
    if (existing.isEmpty) {
      _db.execute(
        'INSERT INTO review_card(kind, item_id, box, due_on) VALUES (?, ?, 1, ?)',
        [kind, itemId, today],
      );
    } else if (resetToBox1) {
      _db.execute(
        'UPDATE review_card SET box = 1, due_on = ? WHERE kind = ? AND item_id = ?',
        [today, kind, itemId],
      );
    }
  }

  List<ReviewCard> getDueCards() {
    final today = _todayIso();
    final rows = _db.select(
      'SELECT id, kind, item_id, box, due_on FROM review_card WHERE due_on <= ? ORDER BY box, due_on, id',
      [today],
    );
    return rows
        .map(
          (r) => ReviewCard(
            id: r['id'] as int,
            kind: r['kind'] as String,
            itemId: r['item_id'] as int,
            box: r['box'] as int,
            dueOn: r['due_on'] as String,
          ),
        )
        .toList();
  }

  Map<int, int> getBoxCounts() {
    final counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    final rows = _db.select('SELECT box, COUNT(*) AS cnt FROM review_card GROUP BY box');
    for (final r in rows) {
      final b = r['box'] as int;
      counts[b] = r['cnt'] as int;
    }
    return counts;
  }

  void recordReview(ReviewCard card, {required bool correct}) {
    final now = DateTime.now().toIso8601String();
    _db.execute(
      'INSERT INTO review_log(card_id, answered_at, correct) VALUES (?, ?, ?)',
      [card.id, now, correct ? 1 : 0],
    );

    final nextBox = correct ? (card.box < 5 ? card.box + 1 : 5) : 1;
    final nextDue = _addDaysIso(leitnerDays[nextBox - 1]);
    _db.execute(
      'UPDATE review_card SET box = ?, due_on = ? WHERE id = ?',
      [nextBox, nextDue, card.id],
    );
  }
}
