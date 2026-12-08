import 'package:flutter/material.dart';

import '../app_state.dart';
import '../lines.dart';
import '../progress.dart';
import '../widgets/gate.dart';
import '../widgets/mimi.dart';
import 'home.dart';

/// Shown when the parent-set session time is over.
class ByeScreen extends StatefulWidget {
  const ByeScreen({super.key});

  @override
  State<ByeScreen> createState() => _ByeScreenState();
}

class _ByeScreenState extends State<ByeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => voice.sayAll(Lines.bye(progress.childName)));
  }

  Future<void> _unlock() async {
    if (await parentGate(context) && mounted) {
      Session.restart();
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF283593),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: _unlock,
                icon: const Icon(Icons.lock_outline, color: Colors.white38),
              ),
            ),
            const Spacer(),
            const Text('🌙 ⭐ ✨', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 20),
            const Mimi(size: 200, sleepy: true),
            const SizedBox(height: 20),
            const Text('நாளைக்கு பாக்கலாம்!\nSee you tomorrow!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.w700)),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
