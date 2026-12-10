import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final cy = size.height / 2;
    final startX = size.width / 2 - 36;
    for (var i = 0; i < 3; i++) {
      final radius =
          8 + 6 * math.sin((progress.value + i / 3) * 2 * math.pi);
      canvas.drawCircle(Offset(startX + i * 36, cy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
