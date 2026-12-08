import 'package:flutter/material.dart';

import 'progress.dart';
import 'screens/bye.dart';
import 'voice.dart';

final progress = Progress();
final voice = Voice();

bool sessionOver() => Session.over(progress.sessionMinutes);

void goBye(BuildContext context) {
  voice.stop();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const ByeScreen()),
    (r) => false,
  );
}
