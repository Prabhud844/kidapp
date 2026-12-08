import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_state.dart';
import 'data.dart';

class AiError implements Exception {
  final String message;
  AiError(this.message);
  @override
  String toString() => message;
}

/// Mimi's free-talk brain. Uses any OpenAI-compatible chat API
/// (OpenAI, Groq, OpenRouter, Gemini's OpenAI endpoint...). Parent sets the
/// URL / model / key in Parent settings; nothing is hard-coded.
class AiTeacher {
  final List<Map<String, String>> _history = [];

  void reset() => _history.clear();

  String _system() {
    final name = progress.childName.isEmpty ? 'the child' : progress.childName;
    final langs = progress.langs.map((c) => Lang.of(c).label).join(', ');
    final stage = progress.minStage;
    final tamilShare = stage == 0
        ? 'Speak mostly in Tamil; only the new words are in the learning languages.'
        : stage == 1
            ? 'Use about half Tamil, half learning languages.'
            : 'Use mostly the learning languages, with a little Tamil to help.';
    return '''
You are "Mimi", a warm, playful language teacher talking by voice with $name, a 4-year-old boy from Coimbatore, Tamil Nadu.
His home language is Tamil; he also understands some English. He is learning: $langs.

How to talk:
- Tamil must be natural, everyday spoken Kongu/Coimbatore Tamil (e.g. "கண்ணு", "என்னுங்க", "பாக்கலாமுங்க", "செம்ம"), never formal written Tamil.
- $tamilShare
- When he says something in Tamil, understand it, then teach how to say the key idea in each learning language ($langs). Do NOT expect him to already know foreign words.
- Very short, simple sentences. At most 5 pieces per reply, each under 12 words.
- Praise often. Correct gently. End with ONE easy question or "சொல்லிப் பாரு".

Safety (very important):
- Only child-friendly topics: animals, food, colours, family, play, nature, numbers, feelings.
- Never ask for or repeat his address, phone, school, or full name. Never suggest going anywhere, meeting anyone, buying anything, or opening links.
- No scary, violent, adult, religious-debate or political content. If he says he is hurt, scared or sad, kindly tell him to go to Amma or Appa right now.
- If he asks about something unsuitable, cheerfully change the topic to a word game.

Output ONLY JSON, no other text:
{"say":[{"lang":"ta","text":"..."},{"lang":"en","text":"..."},{"lang":"hi","text":"..."},{"lang":"zh","text":"...","pinyin":"..."}]}
Each piece must be in exactly one language ("ta", "en", "hi" or "zh") because a different voice reads each piece. Hindi in Devanagari, Chinese in simplified characters (put pinyin with tone marks in "pinyin").
''';
  }

  Future<http.Response> _post(Uri url, Map<String, dynamic> body) => http
      .post(url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${progress.aiKey}',
          },
          body: jsonEncode(body))
      .timeout(const Duration(seconds: 30));

  Future<List<Seg>> talk(String childSaid) async {
    final base = progress.aiBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final url = Uri.parse('$base/chat/completions');
    final msgs = <Map<String, String>>[
      {'role': 'system', 'content': _system()},
      ..._history,
      {'role': 'user', 'content': childSaid},
    ];
    Map<String, dynamic> body(bool jsonMode) => {
          'model': progress.aiModel,
          'temperature': 0.6,
          'max_tokens': 400,
          'messages': msgs,
          if (jsonMode) 'response_format': {'type': 'json_object'},
        };

    var res = await _post(url, body(true));
    if (res.statusCode == 400) res = await _post(url, body(false));
    if (res.statusCode != 200) {
      final b = utf8.decode(res.bodyBytes);
      throw AiError(
          'HTTP ${res.statusCode}: ${b.length > 200 ? b.substring(0, 200) : b}');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes));
    final content = '${data['choices'][0]['message']['content'] ?? ''}';
    final segs = parseSegs(content);
    _history
      ..add({'role': 'user', 'content': childSaid})
      ..add({'role': 'assistant', 'content': content});
    while (_history.length > 16) {
      _history.removeAt(0);
    }
    return segs;
  }

  static List<Seg> parseSegs(String content) {
    final s = content.indexOf('{');
    final e = content.lastIndexOf('}');
    if (s < 0 || e <= s) return [Seg('ta', content)];
    try {
      final m = jsonDecode(content.substring(s, e + 1));
      final list = m['say'] as List;
      final out = <Seg>[];
      for (final x in list) {
        final lang = '${x['lang'] ?? 'ta'}';
        final text = '${x['text'] ?? ''}'.trim();
        if (text.isEmpty || text.contains('http')) continue;
        final code = const ['ta', 'en', 'hi', 'zh'].contains(lang) ? lang : 'ta';
        final py = x['pinyin'];
        out.add(Seg(code, text, py == null ? null : '$py'));
      }
      return out.isEmpty ? [const Seg('ta', 'சூப்பர் கண்ணு!')] : out;
    } catch (_) {
      return [Seg('ta', content)];
    }
  }
}
