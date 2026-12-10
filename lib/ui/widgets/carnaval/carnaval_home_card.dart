import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/config/carnaval_config.dart';
import '../../../core/theme/carnaval_colors.dart';
import '../../../data/carnaval_content.dart';
import '../smart_image.dart';

class CarnavalHomeCard extends StatefulWidget {
  const CarnavalHomeCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<CarnavalHomeCard> createState() => _CarnavalHomeCardState();
}

class _CarnavalHomeCardState extends State<CarnavalHomeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 350;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final pulse = 0.55 + (_controller.value * 0.45);
              return Container(
                height: 142,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CarnavalColors.magenta.withValues(
                        alpha: 0.22 + (pulse * 0.12),
                      ),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                    BoxShadow(
                      color: CarnavalColors.orange.withValues(alpha: 0.14),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        SmartImage(
                          url: carnavalSecondaryImage,
                          alignment: Alignment.centerRight,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                CarnavalColors.ink.withValues(alpha: 0.97),
                                CarnavalColors.plum.withValues(alpha: 0.9),
                                CarnavalColors.wine.withValues(alpha: 0.5),
                                Colors.transparent,
                              ],
                              stops: const [0, 0.45, 0.72, 1],
                            ),
                          ),
                        ),
                        CustomPaint(
                          painter: _SparklePainter(
                            phase: _controller.value,
                            color: CarnavalColors.gold,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _Badge(pulse: pulse),
                                    const SizedBox(height: 8),
                                    Text(
                                      'O Carnaval volta ao\nCentro Histórico',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            height: 1.08,
                                            fontSize: compact ? 17 : 19,
                                            letterSpacing: -0.2,
                                          ),
                                    ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.12,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha: 0.16,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            '05—10 FEV 2027',
                                            style: const TextStyle(
                                              color: CarnavalColors.gold,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.1,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            CarnavalConfig.countdownLabel(now),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.78,
                                              ),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (!compact) ...[
                                const SizedBox(width: 8),
                                _DateMedallion(pulse: pulse),
                              ],
                              const SizedBox(width: 4),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.22),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: CarnavalColors.lime,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: CarnavalColors.lime.withValues(alpha: pulse),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'BARREIRAS FOLIA 2027',
          style: TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.8,
          ),
        ),
      ],
    );
  }
}

class _DateMedallion extends StatelessWidget {
  const _DateMedallion({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 84,
      decoration: BoxDecoration(
        gradient: CarnavalColors.carnival,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: CarnavalColors.magenta.withValues(
              alpha: 0.35 + pulse * 0.15,
            ),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text(
            '05—10',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
              height: 1,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'FEV',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.phase, required this.color});

  final double phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    const spots = [
      Offset(0.76, 0.18),
      Offset(0.9, 0.42),
      Offset(0.68, 0.8),
      Offset(0.52, 0.14),
      Offset(0.86, 0.74),
      Offset(0.6, 0.55),
    ];
    for (var i = 0; i < spots.length; i++) {
      final pulse = (math.sin((phase * math.pi * 2) + i) + 1) / 2;
      final spot = Offset(spots[i].dx * size.width, spots[i].dy * size.height);
      final radius = 1.4 + pulse * 2.2;
      paint.color = (i.isEven ? color : Colors.white).withValues(
        alpha: 0.24 + pulse * 0.38,
      );
      canvas.drawCircle(spot, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.color != color;
}
