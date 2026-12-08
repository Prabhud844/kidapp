import 'dart:math';

import 'data.dart';

/// Kind, lenient checking of a small child's pronunciation.
String _norm(String s, String lang) {
  var t = s.toLowerCase().trim();
  t = t.replaceAll(RegExp(r'[\p{P}\p{S}]', unicode: true), ' ');
  if (lang == 'hi') {
    t = t.replaceAll('ँ', 'ं').replaceAll('़', '');
  }
  if (lang == 'zh') {
    t = t.replaceAll(RegExp(r'\s+'), '');
  } else {
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
  return t;
}

double _sim(String a, String b) {
  final x = a.runes.toList();
  final y = b.runes.toList();
  if (x.isEmpty || y.isEmpty) return 0;
  var prev = List<int>.generate(y.length + 1, (i) => i);
  for (var i = 1; i <= x.length; i++) {
    final cur = List<int>.filled(y.length + 1, 0);
    cur[0] = i;
    for (var j = 1; j <= y.length; j++) {
      final cost = x[i - 1] == y[j - 1] ? 0 : 1;
      cur[j] = min(min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
    }
    prev = cur;
  }
  return 1 - prev[y.length] / max(x.length, y.length);
}

bool heardMatches(Word w, String lang, String heard) {
  final h = _norm(heard, lang);
  if (h.isEmpty) return false;
  final targets = [w.text(lang), ...w.alts]
      .map((t) => _norm(t, lang))
      .where((t) => t.isNotEmpty);
  for (final t in targets) {
    if (h.contains(t)) return true;
    if (lang == 'zh') {
      final tc = t.runes.toSet();
      final common = tc.intersection(h.runes.toSet()).length;
      if (common / tc.length >= 0.5) return true;
    } else {
      for (final part in [h, ...h.split(' ')]) {
        if (_sim(part, t) >= 0.7) return true;
      }
    }
  }
  return false;
}
