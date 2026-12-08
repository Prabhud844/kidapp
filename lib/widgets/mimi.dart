import 'package:flutter/material.dart';

/// Mimi, the teacher: a simple drawn face whose mouth moves while talking,
/// with a green glow while listening.
class Mimi extends StatefulWidget {
  final double size;
  final bool talking;
  final bool listening;
  final bool sleepy;
  const Mimi(
      {super.key,
      this.size = 140,
      this.talking = false,
      this.listening = false,
      this.sleepy = false});

  @override
  State<Mimi> createState() => _MimiState();
}

class _MimiState extends State<Mimi> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 220))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _MimiPainter(
            open: widget.talking ? _c.value : 0,
            listening: widget.listening,
            sleepy: widget.sleepy,
            pulse: _c.value,
          ),
        ),
      ),
    );
  }
}

class _MimiPainter extends CustomPainter {
  final double open;
  final bool listening;
  final bool sleepy;
  final double pulse;
  _MimiPainter(
      {required this.open,
      required this.listening,
      required this.sleepy,
      required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    final r = s * 0.40;

    if (listening) {
      canvas.drawCircle(
          c,
          r + s * (0.05 + 0.04 * pulse),
          Paint()
            ..color = const Color(0xFF66BB6A).withValues(alpha: 0.45));
    }
    // hair
    canvas.drawCircle(c.translate(0, -s * 0.03), r * 1.05,
        Paint()..color = const Color(0xFF4E342E));
    // face
    canvas.drawCircle(
        c.translate(0, s * 0.03), r * 0.92, Paint()..color = const Color(0xFFFFD7B5));
    // fringe
    final fringe = Path()
      ..moveTo(c.dx - r * 0.9, c.dy - r * 0.15)
      ..quadraticBezierTo(c.dx - r * 0.3, c.dy - r * 0.75, c.dx + r * 0.1,
          c.dy - r * 0.55)
      ..quadraticBezierTo(c.dx + r * 0.6, c.dy - r * 0.75, c.dx + r * 0.9,
          c.dy - r * 0.15)
      ..lineTo(c.dx + r * 0.9, c.dy - r)
      ..lineTo(c.dx - r * 0.9, c.dy - r)
      ..close();
    canvas.drawPath(fringe, Paint()..color = const Color(0xFF4E342E));
    // flower clip
    canvas.drawCircle(Offset(c.dx + r * 0.75, c.dy - r * 0.7), r * 0.16,
        Paint()..color = const Color(0xFFFF4081));
    canvas.drawCircle(Offset(c.dx + r * 0.75, c.dy - r * 0.7), r * 0.06,
        Paint()..color = const Color(0xFFFFEB3B));
    // pottu
    canvas.drawCircle(Offset(c.dx, c.dy - r * 0.32), r * 0.05,
        Paint()..color = const Color(0xFFD32F2F));
    // cheeks
    final cheek = Paint()..color = const Color(0xFFFF8A80).withValues(alpha: 0.55);
    canvas.drawCircle(Offset(c.dx - r * 0.5, c.dy + r * 0.25), r * 0.13, cheek);
    canvas.drawCircle(Offset(c.dx + r * 0.5, c.dy + r * 0.25), r * 0.13, cheek);
    // eyes
    final eye = Paint()
      ..color = const Color(0xFF212121)
      ..strokeWidth = s * 0.02
      ..strokeCap = StrokeCap.round
      ..style = sleepy ? PaintingStyle.stroke : PaintingStyle.fill;
    for (final dx in [-0.33, 0.33]) {
      final e = Offset(c.dx + r * dx, c.dy - r * 0.02);
      if (sleepy) {
        canvas.drawArc(Rect.fromCircle(center: e, radius: r * 0.12), 0.2, 2.7,
            false, eye);
      } else {
        canvas.drawCircle(e, r * 0.11, eye);
        canvas.drawCircle(e.translate(r * 0.04, -r * 0.04), r * 0.04,
            Paint()..color = Colors.white);
      }
    }
    // mouth
    final m = Offset(c.dx, c.dy + r * 0.45);
    if (open > 0.05) {
      canvas.drawOval(
          Rect.fromCenter(
              center: m, width: r * 0.42, height: r * (0.08 + 0.3 * open)),
          Paint()..color = const Color(0xFFC62828));
    } else {
      canvas.drawArc(
          Rect.fromCenter(center: m.translate(0, -r * 0.1), width: r * 0.5, height: r * 0.3),
          0.3,
          2.5,
          false,
          Paint()
            ..color = const Color(0xFFC62828)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.025
            ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(covariant _MimiPainter old) =>
      old.open != open ||
      old.listening != listening ||
      old.sleepy != sleepy ||
      old.pulse != pulse;
}
