import 'package:flutter/material.dart';

import '../ai_teacher.dart';
import '../app_state.dart';
import '../data.dart';
import '../progress.dart';

class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  late final _name = TextEditingController(text: progress.childName);
  late final _url = TextEditingController(text: progress.aiBaseUrl);
  late final _model = TextEditingController(text: progress.aiModel);
  late final _key = TextEditingController(text: progress.aiKey);
  bool _showKey = false;
  String _aiTest = '';
  Map<String, bool>? _voices;

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _model.dispose();
    _key.dispose();
    super.dispose();
  }

  void _saveAi() {
    progress.aiBaseUrl = _url.text;
    progress.aiModel = _model.text;
    progress.aiKey = _key.text;
  }

  Future<void> _testAi() async {
    _saveAi();
    setState(() => _aiTest = 'Testing…');
    try {
      final segs = await AiTeacher().talk('வணக்கம் மிமி!');
      setState(() => _aiTest =
          '✅ Works: ${segs.map((s) => '[${s.lang}] ${s.text}').join('  ')}');
      await voice.sayAll(segs);
    } catch (e) {
      setState(() => _aiTest = '❌ $e');
    }
  }

  Future<void> _checkVoices() async {
    final m = <String, bool>{};
    for (final l in Lang.all) {
      m[l.code] = await voice.ttsHas(l.code);
    }
    setState(() => _voices = m);
    for (final l in Lang.all) {
      await voice.say(l.code, allWords.first.text(l.code));
    }
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
            'All stars and learned words will be cleared on this phone. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Reset')),
        ],
      ),
    );
    if (ok == true) {
      await progress.resetProgress();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final minutesUsed = DateTime.now().difference(Session.start).inMinutes;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => _saveAi(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Parent settings')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _h('Progress'),
            for (final l in Lang.learning)
              ListTile(
                leading: CircleAvatar(
                    backgroundColor: l.color,
                    child: Text(l.badge,
                        style: const TextStyle(color: Colors.white))),
                title: Text(l.label),
                subtitle: Text(
                    '⭐ ${progress.stars(l.code)} stars · ${progress.learnedCount(l.code)}/${allWords.length} words learned · stage ${progress.stage(l.code)}'),
              ),
            Text(
                'Teaching style moves from Tamil-first (stage 0) to mostly the new language (stage 2) as stars grow: 15 stars → stage 1, 40 → stage 2.',
                style: const TextStyle(color: Colors.black54)),
            const Divider(height: 32),
            _h('Child'),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                  labelText: "Child's name (Mimi says it, e.g. அருண்)"),
              onChanged: (v) => progress.childName = v,
            ),
            const SizedBox(height: 16),
            Text('Session limit: ${progress.sessionMinutes} min  (used $minutesUsed min)'),
            Slider(
              min: 5,
              max: 60,
              divisions: 11,
              value: progress.sessionMinutes.toDouble().clamp(5.0, 60.0),
              label: '${progress.sessionMinutes} min',
              onChanged: (v) => setState(() => progress.sessionMinutes = v.round()),
            ),
            OutlinedButton(
              onPressed: () {
                Session.restart();
                setState(() {});
              },
              child: const Text('Start a fresh session now'),
            ),
            const SizedBox(height: 16),
            const Text('Languages to learn'),
            for (final l in Lang.learning)
              CheckboxListTile(
                value: progress.langs.contains(l.code),
                title: Text(l.label),
                onChanged: (v) {
                  final set = progress.langs.toSet();
                  if (v == true) {
                    set.add(l.code);
                  } else if (set.length > 1) {
                    set.remove(l.code);
                  }
                  setState(() => progress.langs = set.toList());
                },
              ),
            Text('Voice speed: ${progress.speechRate.toStringAsFixed(2)}'),
            Slider(
              min: 0.25,
              max: 0.6,
              value: progress.speechRate.clamp(0.25, 0.6),
              onChanged: (v) => setState(() {
                progress.speechRate = v;
                voice.rate = v;
              }),
            ),
            OutlinedButton(
              onPressed: _checkVoices,
              child: const Text('Check phone voices (Tamil / English / Hindi / Chinese)'),
            ),
            if (_voices != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${Lang.all.map((l) => '${l.label}: ${_voices![l.code]! ? '✅' : '❌'}').join('   ')}\n'
                  'If any is ❌: Settings → Google → "Speech services by Google" (or Text-to-speech output) → Install voice data, and download that language. '
                  'For the microphone, add the language in Google voice typing → Languages and Offline speech recognition.',
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            const Divider(height: 32),
            _h('Talk with Mimi (AI)'),
            const Text(
              'Lessons work without this. Free talk needs internet and an API key from an OpenAI-compatible service. '
              'The key is stored only on this phone. Use a key with a monthly spending limit.',
              style: TextStyle(color: Colors.black54),
            ),
            TextField(
                controller: _url,
                decoration: const InputDecoration(labelText: 'API base URL')),
            TextField(
                controller: _model,
                decoration: const InputDecoration(labelText: 'Model')),
            TextField(
              controller: _key,
              obscureText: !_showKey,
              decoration: InputDecoration(
                labelText: 'API key',
                suffixIcon: IconButton(
                  icon: Icon(_showKey ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _showKey = !_showKey),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton(onPressed: _testAi, child: const Text('Save & test')),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    _key.clear();
                    _saveAi();
                    setState(() => _aiTest = 'Key removed.');
                  },
                  child: const Text('Remove key'),
                ),
              ],
            ),
            if (_aiTest.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(top: 8), child: Text(_aiTest)),
            const Divider(height: 32),
            OutlinedButton(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              onPressed: _reset,
              child: const Text('Reset all progress'),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _h(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      );
}
