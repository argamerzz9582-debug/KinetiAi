import 'package:flutter/material.dart';
import 'package:ui/widgets/kinetix_glass.dart';

/// Resolution-independent product mark shared by personal workspace surfaces.
class KinetixMark extends StatelessWidget {
  const KinetixMark({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Kinetix AI',
    image: true,
    child: SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _KinetixMarkPainter()),
    ),
  );
}

class _KinetixMarkPainter extends CustomPainter {
  const _KinetixMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64, size.height / 64);
    final body = Path()
      ..moveTo(8, 6)
      ..lineTo(20, 6)
      ..lineTo(20, 27)
      ..lineTo(40, 6)
      ..lineTo(56, 6)
      ..lineTo(32, 32)
      ..lineTo(57, 58)
      ..lineTo(40, 58)
      ..lineTo(20, 37)
      ..lineTo(20, 58)
      ..lineTo(8, 58)
      ..close();
    canvas.drawPath(body, Paint()..color = KinetixColors.cyan);
    final motion = Path()
      ..moveTo(44, 19)
      ..lineTo(56, 19)
      ..lineTo(44, 32)
      ..lineTo(56, 45)
      ..lineTo(44, 45)
      ..lineTo(32, 32)
      ..close();
    canvas.drawPath(motion, Paint()..color = KinetixColors.violet);
  }

  @override
  bool shouldRepaint(covariant _KinetixMarkPainter oldDelegate) => false;
}
