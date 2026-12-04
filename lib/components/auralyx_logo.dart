import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Logo + nome + tagline (telas de Login / Create Account).
class AuralyxLogo extends StatelessWidget {
  const AuralyxLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AuralyxColors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: CustomPaint(
              size: const Size(28, 28),
              painter: _NotePainter(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Auralyx',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3),
        ),
        const SizedBox(height: 5),
        const Text(
          'EXPERIENCE THE NEON NOCTURNE',
          style: TextStyle(
            color: AuralyxColors.textSecondary,
            fontSize: 8,
            letterSpacing: 0.9,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _NotePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = AuralyxColors.primary;
    final w = size.width;
    final h = size.height;

    // cabeças das notas
    canvas.drawOval(Rect.fromLTWH(w * 0.05, h * 0.62, w * 0.34, h * 0.26), p);
    canvas.drawOval(Rect.fromLTWH(w * 0.55, h * 0.52, w * 0.34, h * 0.26), p);
    // hastes
    canvas.drawRect(Rect.fromLTWH(w * 0.31, h * 0.18, w * 0.08, h * 0.58), p);
    canvas.drawRect(Rect.fromLTWH(w * 0.81, h * 0.08, w * 0.08, h * 0.58), p);
    // barra que une as notas
    final beam = Path()
      ..moveTo(w * 0.31, h * 0.18)
      ..lineTo(w * 0.89, h * 0.08)
      ..lineTo(w * 0.89, h * 0.30)
      ..lineTo(w * 0.31, h * 0.40)
      ..close();
    canvas.drawPath(beam, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
