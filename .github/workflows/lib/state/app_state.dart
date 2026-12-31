import 'package:flutter/material.dart';

import '../data/content_db.dart';
import '../data/user_db.dart';
import '../models/nannool_models.dart';

class AppState extends ChangeNotifier {
  AppState({required this.contentDb, required this.userDb}) {
    _loadSettings();
    _refreshUserLists();
  }

  final ContentDatabase contentDb;
  final UserDatabase userDb;

  ThemeMode _themeMode = ThemeMode.system;
  double _textScale = 1.0;
  bool _showWordSplit = false;
  List<FavoriteItem> _favorites = const [];
  List<ReviewCard> _dueCards = const [];
  Map<int, int> _boxCounts = const {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

  ThemeMode get themeMode => _themeMode;
  double get textScale => _textScale;
  bool get showWordSplit => _showWordSplit;
  List<FavoriteItem> get favorites => _favorites;
  List<ReviewCard> get dueCards => _dueCards;
  Map<int, int> get boxCounts => _boxCounts;
  String get contentVersion => contentDb.contentVersion;

  void _loadSettings() {
    final t = userDb.getSetting('theme_mode');
    if (t == 'light') {
      _themeMode = ThemeMode.light;
    } else if (t == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }

    final s = double.tryParse(userDb.getSetting('text_scale') ?? '');
    if (s != null) {
      _textScale = s.clamp(1.0, 2.0);
    }

    _showWordSplit = userDb.getSetting('show_word_split') == '1';
  }

  void _refreshUserLists() {
    _favorites = userDb.getFavorites();
    _dueCards = userDb.getDueCards();
    _boxCounts = userDb.getBoxCounts();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    final val = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    userDb.setSetting('theme_mode', val);
    notifyListeners();
  }

  void setTextScale(double scale) {
    _textScale = scale.clamp(1.0, 2.0);
    userDb.setSetting('text_scale', _textScale.toStringAsFixed(2));
    notifyListeners();
  }

  void setShowWordSplit(bool value) {
    _showWordSplit = value;
    userDb.setSetting('show_word_split', value ? '1' : '0');
    notifyListeners();
  }

  bool isFavorite(int sutraNo) => _favorites.any((f) => f.sutraNo == sutraNo);

  FavoriteItem? favoriteFor(int sutraNo) => userDb.getFavorite(sutraNo);

  void toggleFavorite(int sutraNo, {String? note}) {
    if (isFavorite(sutraNo) && note == null) {
      userDb.removeFavorite(sutraNo);
    } else {
      userDb.saveFavorite(sutraNo, note: note ?? '');
    }
    _refreshUserLists();
    notifyListeners();
  }

  void saveFavoriteNote(int sutraNo, String note) {
    userDb.saveFavorite(sutraNo, note: note);
    _refreshUserLists();
    notifyListeners();
  }

  void addMissedQuestionToRevision(int questionId) {
    userDb.ensureReviewCard(kind: 'question', itemId: questionId, resetToBox1: true);
    _refreshUserLists();
    notifyListeners();
  }

  void recordReview(ReviewCard card, {required bool correct}) {
    userDb.recordReview(card, correct: correct);
    _refreshUserLists();
    notifyListeners();
  }

  @override
  void dispose() {
    contentDb.close();
    userDb.close();
    super.dispose();
  }
}
