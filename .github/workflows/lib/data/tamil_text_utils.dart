import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// Tamil normalization and search helpers matching specification section 5.
class TamilTextUtils {
  static final RegExp _zwChars = RegExp(r'[\u200C\u200D\uFEFF]');
  static final RegExp _spaces = RegExp(r'\s+');
  static const String _pulli = '\u0BCD'; // ்

  /// Normalise text to NFC and strip zero-width joiners/non-joiners.
  static String normalize(String input) {
    final stripped = input.replaceAll(_zwChars, '');
    return unorm.nfc(stripped).trim();
  }

  /// Remove whitespace for matching verse words joined or split by metre.
  static String compact(String input) {
    return normalize(input).replaceAll(_spaces, '');
  }

  /// If a Tamil word ends with pulli (்), return the variant without final pulli.
  static String stripFinalPulli(String input) {
    final norm = normalize(input);
    if (norm.endsWith(_pulli) && norm.length > 1) {
      return norm.substring(0, norm.length - 1);
    }
    return norm;
  }

  /// SQLite FTS5 trigram requires at least 3 Unicode code points.
  static bool canUseTrigram(String input) {
    return normalize(input).runes.length >= 3;
  }

  /// Escape double quotes for safe FTS5 phrase queries.
  static String toFtsPhrase(String input) {
    final escaped = normalize(input).replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Return true if query is purely an integer sutra number between 1 and 462.
  static int? parseSutraNumber(String input) {
    final trimmed = input.trim();
    final numVal = int.tryParse(trimmed);
    if (numVal != null && numVal >= 1 && numVal <= 462) {
      return numVal;
    }
    return null;
  }
}
