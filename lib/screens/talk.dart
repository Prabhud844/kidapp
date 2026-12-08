import 'package:flutter/material.dart';

import '../ai_teacher.dart';
import '../app_state.dart';
import '../data.dart';
import '../lines.dart';
import '../widgets/mimi.dart';

/// Free voice conversation with Mimi (needs internet + AI key set by parent).
class TalkScreen extends StatefulWidget {
  const TalkScreen({super.key});

  @override
  State<TalkScreen> createState() => _TalkScreenState();
}

class _TalkScreenState extends State<TalkScreen> {
  final _ai = AiTeacher();
  List<Seg> _reply = [];
  String _heard = '';
  String _micLang = 'ta';
  bool _busy = false;
  bool _thinking = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _hello());
  }

  @override
  void dispose() {
    voice.stop();
    super.dispose();
  }

  Future<void> _hello() async {
    final segs = progress.aiReady
        ? Lines.talkHello(progress.childName)
        : Lines.talkLocked();
    setState(() => _reply = segs);
    await voice.sayAll(segs);
  }

  Future<void> _mic() async {
    if (_busy || !progress.aiReady) return;
    if (sessionOver()) return goBye(context);
    setState(() {
      _busy = true;
      _heard = '';
      _error = '';
    });
    await voice.stop();
    final heard = await voice.listen(_micLang, seconds: 8);
    if (!mounted) return;
    if (heard == null) {
      await voice.sayAll(Lines.noMic());
    } else if (heard.trim().isEmpty) {
      await voice.sayAll(Lines.notHeard());
    } else {
      setState(() {
        _heard = heard;
        _thinking = true;
      });
      try {
        final segs = await _ai.talk(heard);
        if (!mounted) return;
        setState(() {
          _reply = segs;
          _thinking = false;
        });
        await voice.sayAll(segs);
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _thinking = false;
          _error = '$e';
        });
        await voice.sayAll(Lines.noNet());
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF59D),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    iconSize: 34,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.home_rounded),
                  ),
                  const Spacer(),
                  IconButton.filledTonal(
                    iconSize: 34,
                    onPressed: _busy ? null : () => voice.sayAll(_reply),
                    icon: const Icon(Icons.replay_rounded),
                  ),
                ],
              ),
            ),
            ListenableBuilder(
              listenable: voice,
              builder: (context, _) => Mimi(
                  size: 180,
                  talking: voice.speaking,
                  listening: voice.listening),
            ),
            if (_thinking)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text('🤔 …', style: TextStyle(fontSize: 30)),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  if (_heard.isNotEmpty)
                    Align(
                      alignment: Alignment.centerRight,
                      child: _bubble('🗣️ $_heard', Colors.white, Colors.black87),
                    ),
                  for (final s in _reply)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: _busy ? null : () => voice.say(s.lang, s.text),
                        child: _bubble(
                          s.note == null ? s.text : '${s.text}\n${s.note}',
                          Lang.of(s.lang).color.withValues(alpha: 0.15),
                          Lang.of(s.lang).color,
                        ),
                      ),
                    ),
                  if (_error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('For parents: $_error',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black45)),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _micLangChip('ta', 'தமிழ்'),
                const SizedBox(width: 10),
                _micLangChip('en', 'English'),
              ],
            ),
            const SizedBox(height: 10),
            ListenableBuilder(
              listenable: voice,
              builder: (context, _) => SizedBox(
                width: 130,
                height: 130,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: const CircleBorder(),
                    backgroundColor: voice.listening
                        ? Colors.green
                        : (progress.aiReady ? Colors.deepOrange : Colors.grey),
                  ),
                  onPressed: _busy ? null : _mic,
                  child: Icon(
                      voice.listening ? Icons.hearing_rounded : Icons.mic_rounded,
                      size: 70),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _micLangChip(String code, String label) => ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 18)),
        selected: _micLang == code,
        onSelected: (_) => setState(() => _micLang = code),
      );

  Widget _bubble(String text, Color bg, Color fg) => Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(18)),
        child: Text(text,
            style: TextStyle(
                fontSize: 20, color: fg, fontWeight: FontWeight.w600)),
      );
}
