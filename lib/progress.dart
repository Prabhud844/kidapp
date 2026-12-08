import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

/// Settings + learning progress, stored only on the phone.
class Progress extends ChangeNotifier {
  late SharedPreferences _p;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
  }

  // ---------- settings ----------
  String get childName => _p.getString('name') ?? '';
  set childName(String v) {
    _p.setString('name', v.trim());
    notifyListeners();
  }

  int get sessionMinutes => _p.getInt('minutes') ?? 15;
  set sessionMinutes(int v) {
    _p.setInt('minutes', v);
    notifyListeners();
  }

  double get speechRate => _p.getDouble('rate') ?? 0.42;
  set speechRate(double v) {
    _p.setDouble('rate', v);
    notifyListeners();
  }

  List<String> get langs {
    final l = _p.getStringList('langs') ?? const ['en', 'hi', 'zh'];
    final ordered = [for (final x in Lang.learning) if (l.contains(x.code)) x.code];
    return ordered.isEmpty ? const ['en'] : ordered;
  }

  set langs(List<String> v) {
    _p.setStringList('langs', v.isEmpty ? const ['en'] : v);
    notifyListeners();
  }

  String get aiBaseUrl => _p.getString('ai_url') ?? 'https://api.openai.com/v1';
  set aiBaseUrl(String v) => _p.setString('ai_url', v.trim());

  String get aiModel => _p.getString('ai_model') ?? 'gpt-4o-mini';
  set aiModel(String v) => _p.setString('ai_model', v.trim());

  String get aiKey => _p.getString('ai_key') ?? '';
  set aiKey(String v) {
    _p.setString('ai_key', v.trim());
    notifyListeners();
  }

  bool get aiReady => aiKey.isNotEmpty;

  // ---------- progress ----------
  int stars(String lang) => _p.getInt('stars_$lang') ?? 0;

  int get totalStars =>
      Lang.learning.fold(0, (sum, l) => sum + stars(l.code));

  int score(String lang, String wordId) => _p.getInt('w_${lang}_$wordId') ?? 0;

  bool learned(String lang, String wordId) => score(lang, wordId) >= 3;

  int learnedCount(String lang) =>
      allWords.where((w) => learned(lang, w.id)).length;

  /// Lowest score across the enabled languages: used to pick new words first.
  int wordScore(String wordId) {
    var m = 1 << 20;
    for (final l in langs) {
      final s = score(l, wordId);
      if (s < m) m = s;
    }
    return m;
  }

  Future<void> addStar(String lang, String wordId) async {
    await _p.setInt('stars_$lang', stars(lang) + 1);
    await _p.setInt('w_${lang}_$wordId', score(lang, wordId) + 1);
    notifyListeners();
  }

  /// 0 = Tamil-first, 1 = less Tamil, 2 = mostly the learning language.
  int stage(String lang) {
    final s = stars(lang);
    if (s < 15) return 0;
    if (s < 40) return 1;
    return 2;
  }

  int get minStage {
    var m = 2;
    for (final l in langs) {
      final s = stage(l);
      if (s < m) m = s;
    }
    return m;
  }

  Future<void> resetProgress() async {
    for (final k in _p.getKeys().toList()) {
      if (k.startsWith('stars_') || k.startsWith('w_')) await _p.remove(k);
    }
    notifyListeners();
  }
}

/// Parent-controlled daily session length.
class Session {
  static DateTime start = DateTime.now();
  static void restart() => start = DateTime.now();
  static bool over(int minutes) =>
      DateTime.now().difference(start).inMinutes >= minutes;
}
