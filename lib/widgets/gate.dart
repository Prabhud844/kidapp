import 'dart:math';

import 'package:flutter/material.dart';

/// Simple "grown-ups only" check before parent settings.
Future<bool> parentGate(BuildContext context) async {
  final r = Random();
  final a = 6 + r.nextInt(7);
  final b = 6 + r.nextInt(7);
  final ctrl = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Parents only / பெற்றோர் மட்டும்'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$a × $b = ?', style: const TextStyle(fontSize: 28)),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, ctrl.text.trim() == '${a * b}'),
            child: const Text('OK')),
      ],
    ),
  );
  return ok ?? false;
}
