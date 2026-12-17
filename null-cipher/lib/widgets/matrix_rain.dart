import 'dart:math';

import 'package:flutter/material.dart';

/// Chuva de código decorativa (fundo da home).
class MatrixRain extends StatefulWidget {
  const MatrixRain({super.key, required this.color, this.opacity = 0.25});

  final Color color;
  final double opacity;

  @override
  State<MatrixRain> createState() => _MatrixRainState();
}

class _MatrixRainState extends State<MatrixRain>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();
  final _rain = _RainModel();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _RainPainter(_rain, widget.color, widget.opacity, _controller),
    ),
  );
}

class _RainModel {
  static const chars = '01ABCDEF<>/{}#%&*+=:;';
  static const cell = 18.0;
  static const trail = 12;

  final _rnd = Random();
  List<double> heads = [];
  List<double> speeds = [];
  int lastMs = 0;
  Color? cacheColor;
  final cache = <int, TextPainter>{};

  void ensure(int cols, double rows) {
    if (heads.length == cols) return;
    heads = [for (var i = 0; i < cols; i++) -_rnd.nextDouble() * rows];
    speeds = [for (var i = 0; i < cols; i++) 5 + _rnd.nextDouble() * 9];
  }

  void advance(double dt, double rows) {
    for (var i = 0; i < heads.length; i++) {
      heads[i] += speeds[i] * dt;
      if (heads[i] - trail > rows) {
        heads[i] = -_rnd.nextDouble() * 8;
        speeds[i] = 5 + _rnd.nextDouble() * 9;
      }
    }
  }

  TextPainter painterFor(int charIndex, int bucket, Color color) {
    if (cacheColor != color) {
      cache.clear();
      cacheColor = color;
    }
    final key = charIndex * 10 + bucket;
    return cache.putIfAbsent(key, () {
      final alpha = bucket == 0 ? 1.0 : 0.75 - bucket * 0.12;
      return TextPainter(
        text: TextSpan(
          text: chars[charIndex],
          style: TextStyle(
            color: color.withValues(alpha: alpha.clamp(0.05, 1.0).toDouble()),
            fontSize: 14,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
  }
}

class _RainPainter extends CustomPainter {
  _RainPainter(this.model, this.color, this.opacity, Listenable repaint)
    : super(repaint: repaint);

  final _RainModel model;
  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const cell = _RainModel.cell;
    final cols = (size.width / cell).floor();
    final rows = size.height / cell;
    model.ensure(cols, rows);

    final now = DateTime.now().millisecondsSinceEpoch;
    final dt = model.lastMs == 0 ? 0.0 : min(0.1, (now - model.lastMs) / 1000);
    model.lastMs = now;
    model.advance(dt, rows);

    final base = color.withValues(alpha: opacity);
    final tick = (now ~/ 220) % 1000;
    for (var c = 0; c < cols; c++) {
      final head = model.heads[c].floor();
      for (var k = 0; k < _RainModel.trail; k++) {
        final row = head - k;
        if (row < 0 || row > rows) continue;
        final h =
            ((c * 73856093) ^ (row * 19349663) ^ (tick * 83492791)) &
            0x7fffffff;
        final tp = model.painterFor(
          h % _RainModel.chars.length,
          min(k, 5),
          base,
        );
        tp.paint(canvas, Offset(c * cell, row * cell));
      }
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) =>
      old.color != color || old.opacity != opacity;
}
