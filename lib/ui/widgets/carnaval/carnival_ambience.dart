import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/carnaval_colors.dart';

/// Fundo animado do tema Carnaval: brilhos em movimento, poeira dourada,
/// serpentinas e confetes caindo devagar. Fica atrás do Navigator, então
/// aparece em todas as telas cujo Scaffold é transparente.
class CarnivalAmbience extends StatefulWidget {
  const CarnivalAmbience({super.key});

  @override
  State<CarnivalAmbience> createState() => _CarnivalAmbienceState();
}

class _CarnivalAmbienceState extends State<CarnivalAmbience>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _CarnivalAmbiencePainter(_controller),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.x,
    required this.phase,
    required this.speed,
    required this.sway,
    required this.swayFreq,
    required this.width,
    required this.height,
    required this.rotationSpeed,
    required this.colorIndex,
    required this.round,
  });

  final double x;
  final double phase;
  final double speed;
  final double sway;
  final double swayFreq;
  final double width;
  final double height;
  final double rotationSpeed;
  final int colorIndex;
  final bool round;
}

class _CarnivalAmbiencePainter extends CustomPainter {
  _CarnivalAmbiencePainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static final List<_ConfettiPiece> _confetti = _buildConfetti();
  static final List<Offset> _dust = _buildDust();

  static const _palette = [
    CarnavalColors.magenta,
    CarnavalColors.orange,
    CarnavalColors.gold,
    CarnavalColors.teal,
    CarnavalColors.pink,
    CarnavalColors.lime,
  ];

  static List<_ConfettiPiece> _buildConfetti() {
    final random = math.Random(23);
    return List.generate(30, (index) {
      final ribbon = index % 4 == 0;
      return _ConfettiPiece(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        speed: 0.35 + random.nextDouble() * 0.55,
        sway: 16 + random.nextDouble() * 34,
        swayFreq: 0.5 + random.nextDouble() * 1.2,
        width: ribbon ? 2.2 : 4 + random.nextDouble() * 5,
        height: ribbon
            ? 22 + random.nextDouble() * 26
            : 3 + random.nextDouble() * 6,
        rotationSpeed: (random.nextDouble() - 0.5) * 2.4,
        colorIndex: random.nextInt(_palette.length),
        round: index % 7 == 0,
      );
    });
  }

  static List<Offset> _buildDust() {
    final random = math.Random(7);
    return List.generate(44, (_) {
      return Offset(random.nextDouble(), random.nextDouble());
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2B0C3A), Color(0xFF15061D), Color(0xFF100514)],
          stops: [0, 0.5, 1],
        ).createShader(rect),
    );

    _paintGlow(
      canvas,
      size,
      offset: Offset(
        size.width * (0.84 + math.sin(t * math.pi * 2) * 0.06),
        size.height * (0.06 + math.cos(t * math.pi * 2) * 0.04),
      ),
      radius: size.shortestSide * 0.72,
      color: CarnavalColors.magenta,
      alpha: 0.2,
    );
    _paintGlow(
      canvas,
      size,
      offset: Offset(
        size.width * (0.08 + math.cos(t * math.pi * 2) * 0.05),
        size.height * (0.34 + math.sin(t * math.pi * 2) * 0.05),
      ),
      radius: size.shortestSide * 0.66,
      color: CarnavalColors.orange,
      alpha: 0.14,
    );
    _paintGlow(
      canvas,
      size,
      offset: Offset(
        size.width * (0.88 + math.sin((t + 0.4) * math.pi * 2) * 0.05),
        size.height * (0.76 + math.cos((t + 0.4) * math.pi * 2) * 0.04),
      ),
      radius: size.shortestSide * 0.62,
      color: CarnavalColors.teal,
      alpha: 0.14,
    );

    _paintStreamers(canvas, size, t);
    _paintDust(canvas, size, t);
    _paintConfetti(canvas, size, t);
  }

  void _paintGlow(
    Canvas canvas,
    Size size, {
    required Offset offset,
    required double radius,
    required Color color,
    required double alpha,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: alpha * 0.35),
          Colors.transparent,
        ],
        stops: const [0, 0.45, 1],
      ).createShader(Rect.fromCircle(center: offset, radius: radius));
    canvas.drawCircle(offset, radius, paint);
  }

  void _paintStreamers(Canvas canvas, Size size, double t) {
    for (var i = 0; i < 3; i++) {
      final color = [
        CarnavalColors.gold,
        CarnavalColors.pink,
        CarnavalColors.teal,
      ][i];
      final paint = Paint()
        ..color = color.withValues(alpha: 0.11)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      final xBase = size.width * (0.18 + i * 0.32);
      final phase = (t * math.pi * 2) + i * 1.7;
      final path = Path();
      for (var step = 0; step <= 24; step++) {
        final progress = step / 24;
        final y = size.height * progress;
        final x =
            xBase +
            math.sin(progress * math.pi * 4 + phase) * (22 + i * 8) +
            math.cos((t + progress) * math.pi * 2) * 8;
        if (step == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  void _paintDust(Canvas canvas, Size size, double t) {
    final paint = Paint();
    for (var i = 0; i < _dust.length; i++) {
      final spot = _dust[i];
      final twinkle = (math.sin((t * math.pi * 2 * 2) + i * 1.3) + 1) / 2;
      final color =
          _palette[i % 3 == 0
              ? 2
              : i % 3 == 1
              ? 4
              : 3];
      paint.color = color.withValues(alpha: 0.05 + twinkle * 0.14);
      canvas.drawCircle(
        Offset(spot.dx * size.width, spot.dy * size.height),
        0.8 + twinkle * 1.8,
        paint,
      );
    }
  }

  void _paintConfetti(Canvas canvas, Size size, double t) {
    final paint = Paint();
    for (final piece in _confetti) {
      final travel = (piece.phase + t * piece.speed) % 1;
      final y = travel * (size.height + 60) - 30;
      final x =
          piece.x * size.width +
          math.sin((t * piece.swayFreq + piece.phase) * math.pi * 2) *
              piece.sway;
      final edgeFade = math.sin(travel * math.pi);
      final alpha = (0.12 + edgeFade * 0.24).clamp(0.0, 0.4);
      paint.color = _palette[piece.colorIndex].withValues(alpha: alpha);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(
        piece.phase * math.pi * 2 + t * piece.rotationSpeed * math.pi * 2,
      );
      if (piece.round) {
        canvas.drawCircle(Offset.zero, piece.width * 0.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.width,
              height: piece.height,
            ),
            Radius.circular(piece.width * 0.4),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CarnivalAmbiencePainter oldDelegate) =>
      oldDelegate.animation != animation;
}
