import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Avatar ilustrado: silhueta com fones de ouvido sobre degradê roxo/verde.
class AuralyxAvatar extends StatelessWidget {
  final double size;
  final bool ring;

  const AuralyxAvatar({super.key, this.size = 40, this.ring = false});

  @override
  Widget build(BuildContext context) {
    final avatar = ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _AvatarPainter()),
      ),
    );
    if (!ring) return avatar;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AuralyxColors.primary, width: 1.5),
      ),
      child: avatar,
    );
  }
}

class _AvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AuralyxColors.primary, AuralyxColors.accent],
        ).createShader(rect),
    );

    final dark = Paint()..color = const Color(0xFF1A1230);

    // ombros
    final shoulders = Path()
      ..moveTo(w * 0.12, h)
      ..quadraticBezierTo(w * 0.14, h * 0.66, w * 0.5, h * 0.66)
      ..quadraticBezierTo(w * 0.86, h * 0.66, w * 0.88, h)
      ..close();
    canvas.drawPath(shoulders, dark);

    // cabeça
    final head = Offset(w * 0.5, h * 0.42);
    canvas.drawCircle(head, w * 0.16, dark);

    // fones de ouvido
    final band = Paint()
      ..color = AuralyxColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: head, radius: w * 0.24), 3.14159, 3.14159, false, band);

    final cup = Paint()..color = AuralyxColors.textPrimary;
    for (final dx in [0.26, 0.74]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(w * dx, h * 0.45), width: w * 0.08, height: h * 0.16),
          Radius.circular(w * 0.04),
        ),
        cup,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
