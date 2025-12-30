import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class StarBackground extends StatefulWidget {
  final Widget child;
  const StarBackground({super.key, required this.child});

  @override
  State<StarBackground> createState() => _StarBackgroundState();
}

class _StarBackgroundState extends State<StarBackground> with SingleTickerProviderStateMixin {
  late AnimationController _starController;
  Timer? _starTimer;
  Offset _starStart = const Offset(0.8, 0.1);
  Offset _starEnd = const Offset(0.2, 0.5);

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    Timer(const Duration(seconds: 1), () {
      if (mounted) {
        _playShootingStar();
        _starTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
          if (mounted) _playShootingStar();
        });
      }
    });
  }

  @override
  void dispose() {
    _starTimer?.cancel();
    _starController.dispose();
    super.dispose();
  }

  void _playShootingStar() {
    final random = Random();
    setState(() {
      final startX = 0.4 + random.nextDouble() * 0.6;
      final startY = random.nextDouble() * 0.3;
      _starStart = Offset(startX, startY);

      _starEnd = Offset(
        startX - 0.3 - random.nextDouble() * 0.2,
        startY + 0.4 + random.nextDouble() * 0.2,
      );
    });
    _starController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(painter: StarsPainter()),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _starController,
            builder: (context, child) {
              return CustomPaint(
                painter: ShootingStarPainter(
                  progress: _starController.value,
                  start: _starStart,
                  end: _starEnd,
                ),
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }
}

class StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.5);
    for (int i = 0; i < 50; i++) {
      final x = (i * 13 % size.width) + (i * 7 % 20);
      final y = (i * 17 % size.height) + (i * 11 % 20);
      canvas.drawCircle(Offset(x, y), 1.0, paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ShootingStarPainter extends CustomPainter {
  final double progress;
  final Offset start;
  final Offset end;
  ShootingStarPainter({required this.progress, required this.start, required this.end});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0.0 || progress == 1.0) return;
    final paint = Paint()..strokeCap = StrokeCap.round;
    final currentX = start.dx * size.width + (end.dx * size.width - start.dx * size.width) * progress;
    final currentY = start.dy * size.height + (end.dy * size.height - start.dy * size.height) * progress;
    final tailProgress = (progress - 0.15).clamp(0.0, 1.0);
    final tailX = start.dx * size.width + (end.dx * size.width - start.dx * size.width) * tailProgress;
    final tailY = start.dy * size.height + (end.dy * size.height - start.dy * size.height) * tailProgress;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    paint.color = Colors.white.withOpacity(opacity);
    paint.strokeWidth = 2.0;
    canvas.drawLine(Offset(tailX, tailY), Offset(currentX, currentY), paint);
    final glowPaint = Paint()..color = Colors.white.withOpacity(opacity)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(currentX, currentY), 4.0, glowPaint);
    canvas.drawCircle(Offset(currentX, currentY), 2.0, Paint()..color = Colors.white.withOpacity(opacity));
  }
  @override
  bool shouldRepaint(covariant ShootingStarPainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.start != start || oldDelegate.end != end;
}