import 'package:flutter/material.dart';

import '../theme.dart';

/// The router drawing on the home card.
class RouterArt extends StatelessWidget {
  const RouterArt({super.key, this.height = 130});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _RouterPainter()),
    );
  }
}

class _RouterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.022
      ..strokeCap = StrokeCap.round;
    final arcTop = h * 0.04;
    for (var i = 0; i < 3; i++) {
      final r = w * (0.075 + i * 0.055);
      arcPaint.color = GaColors.cyan.withOpacity(1 - i * 0.22);
      canvas.drawArc(
        Rect.fromLTWH(cx - r, arcTop, r * 2, r * 1.5),
        3.49,
        2.44,
        false,
        arcPaint,
      );
    }
    canvas.drawCircle(
      Offset(cx, arcTop + h * 0.16),
      h * 0.022,
      Paint()..color = GaColors.violet,
    );

    final antenna = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.05
      ..strokeCap = StrokeCap.round
      ..color = GaColors.blue.withOpacity(0.85);
    final bodyTop = h * 0.46;
    canvas.drawLine(Offset(cx - w * 0.22, bodyTop + h * 0.02),
        Offset(cx - w * 0.34, h * 0.20), antenna);
    canvas.drawLine(Offset(cx + w * 0.22, bodyTop + h * 0.02),
        Offset(cx + w * 0.34, h * 0.20), antenna);

    final body = Rect.fromLTRB(cx - w * 0.33, bodyTop, cx + w * 0.33, h * 0.86);
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFEAF1FF), Color(0xFFB9C9E6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(body);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(h * 0.07)),
      bodyPaint,
    );

    final ly = body.top + body.height * 0.55;
    final startX = cx - w * 0.20;
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(startX + i * (w * 0.13), ly),
        h * 0.026,
        Paint()..color = i == 0 ? GaColors.success : GaColors.blue.withOpacity(0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Speed dial. The sweep is driven by a measured value.
class Gauge extends StatelessWidget {
  const Gauge({
    super.key,
    required this.value,
    this.max = 200,
    required this.unit,
    required this.caption,
    this.size = 240,
  });

  final double value;
  final double max;
  final String unit;
  final String caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Builder(builder: (ctx) {
        final base = DefaultTextStyle.of(ctx).style;
        return CustomPaint(
          painter: _GaugePainter(
            value: value,
            max: max,
            unit: unit,
            caption: caption,
            base: base,
          ),
        );
      }),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.value,
    required this.max,
    required this.unit,
    required this.caption,
    required this.base,
  });

  final TextStyle base;

  final double value;
  final double max;
  final String unit;
  final String caption;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = s * 0.075;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (s - stroke) / 2 - s * 0.02,
    );
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x33809ABE);
    canvas.drawArc(rect, 2.356, 4.712, false, track);
    final frac = (value / (max <= 0 ? 1 : max)).clamp(0.0, 1.0);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [GaColors.blue, GaColors.violet],
        startAngle: 0,
        endAngle: 4.712,
      ).createShader(rect);
    canvas.drawArc(rect, 2.356, 4.712 * frac, false, arc);

    void drawText(String text, double sizePx, Color color, double dy, {FontWeight weight = FontWeight.w500}) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: base.copyWith(color: color, fontSize: sizePx, fontWeight: weight),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, dy));
    }

    final shown = value >= 100 ? value.round().toString() : value.toStringAsFixed(1);
    drawText(shown, s * 0.26, Colors.white, size.height * 0.36, weight: FontWeight.w700);
    drawText(unit, s * 0.06, const Color(0xCCFFFFFF), size.height * 0.57);
    drawText(caption, s * 0.055, const Color(0xFF8FB6FF), size.height * 0.66);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.value != value || old.unit != unit || old.caption != caption;
}
