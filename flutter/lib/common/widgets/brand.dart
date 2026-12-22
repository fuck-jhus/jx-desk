import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Network globe used as the JX Desk motif.
class NetworkGlobe extends StatelessWidget {
  const NetworkGlobe({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: CustomPaint(
          painter: _GlobePainter(Theme.of(context).colorScheme.primary)));
}

class _GlobePainter extends CustomPainter {
  _GlobePainter(this.color);

  final Color color;

  static const _count = 70;
  static final List<Offset> _nodes = List.generate(_count, (i) {
    final radius = sqrt((i + 0.5) / _count) * (1 - 0.05 * sin(i * 7.0));
    final angle = i * pi * (3 - sqrt(5)) + 0.08 * sin(i * 3.0);
    return Offset(cos(angle), sin(angle)) * radius;
  });
  static final List<(Offset, Offset)> _links = [
    for (var i = 0; i < _count; i++)
      for (var j = i + 1; j < _count; j++)
        if ((_nodes[i] - _nodes[j]).distance < 0.27) (_nodes[i], _nodes[j]),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    Offset at(Offset node) => center + node * radius;

    final line = Paint()
      ..color = color.withOpacity(0.28)
      ..strokeWidth = 0.7;
    for (final (a, b) in _links) {
      canvas.drawLine(at(a), at(b), line);
    }
    for (final i in const [_count - 1, _count - 4, _count - 6, _count - 9]) {
      canvas.drawLine(center, at(_nodes[i]), line);
    }
    final dot = Paint()..color = color;
    for (var i = 0; i < _count; i++) {
      canvas.drawCircle(at(_nodes[i]), i % 3 == 0 ? 1.8 : 1.1, dot);
    }
    canvas.drawCircle(center, 15, Paint()..color = color.withOpacity(0.14));
    canvas.drawCircle(center, 6, dot);
  }

  @override
  bool shouldRepaint(_GlobePainter oldDelegate) => oldDelegate.color != color;
}

/// Landscape behind a peer's platform icon. It is gray, with shades that depend
/// on [seed], unless the user picked a [color].
class PeerBackdrop extends StatelessWidget {
  const PeerBackdrop({Key? key, required this.seed, this.color, this.child})
      : super(key: key);

  final String seed;
  final Color? color;
  final Widget? child;

  static const _shades = [
    [Color(0xFF878F99), Color(0xFF6B737D), Color(0xFF4A515C)],
    [Color(0xFF6B737D), Color(0xFF4A515C), Color(0xFF303743)],
    [Color(0xFF4A515C), Color(0xFF303743), Color(0xFF20252E)],
    [Color(0xFF20252E), Color(0xFF303743), Color(0xFF6B737D)],
  ];

  static Color foregroundOf(Color? color) =>
      color != null && color.computeLuminance() > 0.4
          ? const Color(0xFF0B0C0E)
          : Colors.white;

  List<Color> _shadesOf(Color? color) => color == null
      ? _shades[
          seed.codeUnits.fold(0, (sum, unit) => sum + unit) % _shades.length]
      : [
          color,
          Color.lerp(color, Colors.black, 0.18)!,
          Color.lerp(color, Colors.black, 0.36)!,
        ];

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _BackdropPainter(_shadesOf(color)), child: child);
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.shades);

  final List<Color> shades;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = shades[0]);
    canvas.drawPath(
        Path()
          ..moveTo(0, h * 0.62)
          ..cubicTo(w * 0.3, h * 0.35, w * 0.45, h * 0.95, w, h * 0.42)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = shades[1]);
    canvas.drawPath(
        Path()
          ..moveTo(0, h * 0.86)
          ..cubicTo(w * 0.35, h * 0.62, w * 0.6, h * 1.02, w, h * 0.76)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = shades[2]);
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) =>
      !listEquals(oldDelegate.shades, shades);
}
