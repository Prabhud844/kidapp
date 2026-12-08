import 'dart:math';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../lines.dart';
import '../matcher.dart';
import '../widgets/mimi.dart';

/// One big picture. Mimi introduces it in Tamil, then says it in each
/// learning language and invites the child to repeat.
class LessonScreen extends StatefulWidget {
  final Topic topic;
  const LessonScreen({super.key, required this.topic});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  static const perLesson = 5;
  late List<Word> _words;
  int _index = 0;
  int _run = 0;
  int _earned = 0;
  String? _activeLang;
  String _heard = '';
  bool _celebrate = false;
  bool _finished = false;
  bool _busy = false;

  Word get _word => _words[_index];

  @override
  void initState() {
    super.initState();
    _pickWords();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runWord());
  }

  void _pickWords() {
    final r = Random();
    final list = [...widget.topic.words]..shuffle(r);
    list.sort((a, b) =>
        progress.wordScore(a.id).compareTo(progress.wordScore(b.id)));
    _words = list.take(perLesson).toList();
  }

  @override
  void dispose() {
    _run++;
    voice.stop();
    super.dispose();
  }

  Future<void> _runWord() async {
    final token = ++_run;
    bool alive() => mounted && token == _run;
    if (sessionOver()) return goBye(context);
    setState(() {
      _busy = true;
      _heard = '';
      _activeLang = 'ta';
    });
    final w = _word;
    await voice.sayAll(Lines.intro(w, progress.childName, progress.minStage));
    if (!alive()) return;

    for (final code in progress.langs) {
      final lang = Lang.of(code);
      final stage = progress.stage(code);
      setState(() {
        _activeLang = code;
        _heard = '';
      });
      await voice.sayAll(Lines.lead(lang, stage));
      if (!alive()) return;
      await voice.say(code, w.text(code));
      await Future.delayed(const Duration(milliseconds: 350));
      if (!alive()) return;
      await voice.say(code, w.text(code));
      if (!alive()) return;
      await voice.sayAll(Lines.ask(lang, stage));
      if (!alive()) return;

      for (var attempt = 0; attempt < 2; attempt++) {
        final heard = await voice.listen(code);
        if (!alive()) return;
        if (heard == null) {
          await voice.sayAll(Lines.listenOnly());
          break;
        }
        setState(() => _heard = heard);
        if (heardMatches(w, code, heard)) {
          await progress.addStar(code, w.id);
          if (!alive()) return;
          setState(() {
            _earned++;
            _celebrate = true;
          });
          await voice.sayAll(Lines.praise(lang, stage));
          if (mounted) setState(() => _celebrate = false);
          break;
        }
        if (attempt == 0) {
          await voice.sayAll(Lines.retry());
        } else {
          await voice.sayAll(Lines.goodTry());
        }
        if (!alive()) return;
        await voice.say(code, w.text(code));
        if (!alive()) return;
        if (attempt == 1) break;
      }
      if (!alive()) return;
    }

    setState(() {
      _busy = false;
      _activeLang = null;
    });
    await Future.delayed(const Duration(milliseconds: 900));
    if (!alive()) return;
    _next();
  }

  void _next() {
    voice.stop();
    if (_index + 1 >= _words.length) {
      setState(() => _finished = true);
      voice.sayAll(Lines.lessonDone(_earned));
      return;
    }
    setState(() => _index++);
    _runWord();
  }

  void _again() {
    _pickWords();
    setState(() {
      _index = 0;
      _earned = 0;
      _finished = false;
    });
    _runWord();
  }

  Future<void> _tapLang(String code) async {
    if (_busy) return;
    await voice.say(code, _word.text(code));
  }

  @override
  Widget build(BuildContext context) {
    final langs = ['ta', ...progress.langs];
    return Scaffold(
      backgroundColor: widget.topic.color.withValues(alpha: 0.35),
      body: SafeArea(
        child: _finished ? _doneView() : _lessonView(langs),
      ),
    );
  }

  Widget _topBar() => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
        child: Row(
          children: [
            IconButton.filledTonal(
              iconSize: 34,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.home_rounded),
            ),
            const Spacer(),
            for (var i = 0; i < _words.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Icon(Icons.circle,
                    size: 12,
                    color: i <= _index ? Colors.deepOrange : Colors.black12),
              ),
            const Spacer(),
            Text('⭐ $_earned',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      );

  Widget _lessonView(List<String> langs) {
    final w = _word;
    return Column(
      children: [
        _topBar(),
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: const [
                    BoxShadow(blurRadius: 12, color: Colors.black12)
                  ],
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(w.emoji, style: const TextStyle(fontSize: 170)),
                  ),
                ),
              ),
              AnimatedScale(
                scale: _celebrate ? 1 : 0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.elasticOut,
                child: const Text('🌟', style: TextStyle(fontSize: 150)),
              ),
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final code in langs) _langChip(w, code),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 26,
          child: Text(_heard.isEmpty ? '' : '🗣️ $_heard',
              style: const TextStyle(fontSize: 18, color: Colors.black54)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Row(
            children: [
              ListenableBuilder(
                listenable: voice,
                builder: (context, _) => Mimi(
                    size: 96,
                    talking: voice.speaking,
                    listening: voice.listening),
              ),
              const Spacer(),
              ListenableBuilder(
                listenable: voice,
                builder: (context, _) => Text(
                  voice.listening
                      ? '🎤 கேக்குறேன்…'
                      : voice.speaking
                          ? '👂 கேளு…'
                          : '',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 90,
                height: 90,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      backgroundColor: Colors.deepOrange),
                  onPressed: _next,
                  child: const Icon(Icons.arrow_forward_rounded, size: 48),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _langChip(Word w, String code) {
    final l = Lang.of(code);
    final active = _activeLang == code;
    return GestureDetector(
      onTap: () => _tapLang(code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? l.color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: l.color, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(w.text(code),
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: active ? Colors.white : l.color)),
            if (code == 'zh')
              Text(w.py,
                  style: TextStyle(
                      fontSize: 14,
                      color: active ? Colors.white70 : Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget _doneView() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 140)),
          Text('⭐ × $_earned',
              style:
                  const TextStyle(fontSize: 48, fontWeight: FontWeight.w800)),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _bigButton(Icons.replay_rounded, Colors.green, _again),
              _bigButton(Icons.home_rounded, Colors.deepOrange,
                  () => Navigator.of(context).pop()),
            ],
          ),
        ],
      );

  Widget _bigButton(IconData icon, Color color, VoidCallback onTap) => SizedBox(
        width: 110,
        height: 110,
        child: FilledButton(
          style: FilledButton.styleFrom(
              shape: const CircleBorder(), backgroundColor: color),
          onPressed: onTap,
          child: Icon(icon, size: 56),
        ),
      );
}
