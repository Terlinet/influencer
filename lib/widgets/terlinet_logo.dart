import 'dart:math' as math;

import 'package:flutter/material.dart';

class TerlineTLogo extends StatefulWidget {
  const TerlineTLogo({super.key});

  @override
  State<TerlineTLogo> createState() => _TerlineTLogoState();
}

class _TerlineTLogoState extends State<TerlineTLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: 320,
        height: 60,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            AnimatedBuilder(
              animation: _animationController,
              builder:
                  (context, child) => CustomPaint(
                    painter: MurmurationPainter(),
                    size: const Size(260, 60),
                  ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 60),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'T',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w100,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'E R L I N E',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w200,
                      letterSpacing: 4,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'T',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w100,
                      color: Colors.black,
                    ),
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

class MurmurationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final time = DateTime.now().millisecondsSinceEpoch / 2500.0;

    for (var index = 0; index < 50; index++) {
      final position =
          center +
          Offset(
            math.sin(time + index * 0.4) * 110,
            math.cos(time * 0.4 + index * 0.6) * 40,
          );
      final opacity = 0.25 + (math.sin(time + index).abs() * 0.3);
      canvas.drawCircle(
        position,
        1.2,
        Paint()..color = Colors.black.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant MurmurationPainter oldDelegate) => true;
}
