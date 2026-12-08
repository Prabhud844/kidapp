import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../lines.dart';
import '../widgets/gate.dart';
import '../widgets/mimi.dart';
import 'lesson.dart';
import 'parent.dart';
import 'talk.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _greet());
  }

  Future<void> _greet() async {
    if (!mounted) return;
    if (sessionOver()) return goBye(context);
    await voice.sayAll(Lines.welcome(progress.childName));
  }

  Future<void> _open(Widget screen) async {
    await voice.stop();
    if (!mounted) return;
    if (sessionOver()) return goBye(context);
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Future<void> _parent() async {
    await voice.stop();
    if (!mounted) return;
    if (await parentGate(context) && mounted) {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const ParentScreen()));
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.amber.shade200,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text('⭐ ${progress.totalStars}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _parent,
                    icon: const Icon(Icons.lock_outline, color: Colors.black38),
                    tooltip: 'Parents',
                  ),
                ],
              ),
            ),
            ListenableBuilder(
              listenable: voice,
              builder: (context, _) => GestureDetector(
                onTap: () => voice.sayAll(Lines.welcome(progress.childName)),
                child: Mimi(
                    size: 150,
                    talking: voice.speaking,
                    listening: voice.listening),
              ),
            ),
            const Text('Little Linguist',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE65100))),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                padding: const EdgeInsets.all(14),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                children: [
                  _Tile(
                    emoji: '🎤',
                    label: 'மிமி கூட பேசு',
                    color: const Color(0xFFFFF59D),
                    onTap: () => _open(const TalkScreen()),
                  ),
                  for (final t in topics)
                    _Tile(
                      emoji: t.emoji,
                      label: t.ta,
                      color: t.color,
                      onTap: () => _open(LessonScreen(topic: t)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Tile(
      {required this.emoji,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(28),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 6),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
