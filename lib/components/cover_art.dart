import 'package:flutter/material.dart';
import '../models/mock_data.dart';
import '../theme/app_colors.dart';

enum CoverStyle { rings, waves, leaf, bars, sun, grid, orbit }

class _Pal {
  final Color a;
  final Color b;
  final Color fg;

  const _Pal(this.a, this.b, this.fg);
}

const _palettes = [
  _Pal(Color(0xFF2B1B45), Color(0xFF150F26), AuralyxColors.primary),
  _Pal(Color(0xFF0F3A36), Color(0xFF0A1D1C), AuralyxColors.accent),
  _Pal(Color(0xFF4A1F2B), Color(0xFF20111A), Color(0xFFFF6B81)),
  _Pal(Color(0xFF1B2F55), Color(0xFF0E172E), Color(0xFF6FA8FF)),
  _Pal(Color(0xFF4A3A18), Color(0xFF211A0B), Color(0xFFFFC66B)),
];

/// Capa ilustrada gerada por código (sem precisar de imagens).
/// O mesmo `seed` sempre gera a mesma ilustração.
class CoverArt extends StatelessWidget {
  final int seed;
  final double? size;
  final double radius;
  final bool circle;
  final CoverStyle? style;
  final int? paletteIndex;

  const CoverArt({
    super.key,
    required this.seed,
    this.size,
    this.radius = 10,
    this.circle = false,
    this.style,
    this.paletteIndex,
  });

  static int seedOf(String s) => s.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);

  /// Playlist "Midnight Sessions" usa a folha verde do Figma.
  static Widget playlist(Playlist p, {double? size, double radius = 10}) {
    if (p.id == 'p1') {
      return CoverArt(
        seed: 1,
        size: size,
        radius: radius,
        style: CoverStyle.leaf,
        paletteIndex: 1,
      );
    }
    return CoverArt(seed: seedOf(p.title), size: size, radius: radius);
  }

  /// Capa real da faixa (imagem da API). Se não houver imagem ou ela falhar
  /// ao carregar, usa a ilustração gerada por código.
  static Widget track(Track t, {double? size, double radius = 10, bool circle = false}) {
    final fallback = CoverArt(seed: seedOf(t.title), size: size, radius: radius, circle: circle);
    final url = t.imageUrl;
    if (url == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(circle ? 999 : radius),
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
          loadingBuilder: (context, child, progress) => progress == null ? child : fallback,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = CoverStyle.values.length;
    final st = style ?? CoverStyle.values[seed % n];
    final pal = _palettes[(paletteIndex ?? (seed ~/ n)) % _palettes.length];

    return ClipRRect(
      borderRadius: BorderRadius.circular(circle ? 999 : radius),
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _CoverPainter(st, pal),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  final CoverStyle style;
  final _Pal pal;

  _CoverPainter(this.style, this.pal);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final fg = pal.fg;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [pal.a, pal.b],
        ).createShader(rect),
    );

    switch (style) {
      case CoverStyle.rings:
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(
            Offset(w * 0.5, h * 0.5),
            w * (0.14 + 0.12 * i),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = w * 0.035
              ..color = fg.o(1 - 0.28 * i),
          );
        }
        break;

      case CoverStyle.waves:
        for (var i = 0; i < 3; i++) {
          final y = h * (0.42 + 0.15 * i);
          final path = Path()
            ..moveTo(0, y)
            ..cubicTo(w * 0.25, y - h * 0.18, w * 0.5, y + h * 0.18, w, y - h * 0.04)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close();
          canvas.drawPath(path, Paint()..color = fg.o(0.22 + 0.18 * i));
        }
        break;

      case CoverStyle.leaf:
        canvas.drawCircle(
          Offset(w * 0.5, h * 0.5),
          w * 0.28,
          Paint()..color = Colors.black.withAlpha(110),
        );
        final c = Offset(w * 0.5, h * 0.5);
        final leaf = Path()
          ..moveTo(c.dx, c.dy - w * 0.2)
          ..quadraticBezierTo(c.dx + w * 0.2, c.dy, c.dx, c.dy + w * 0.2)
          ..quadraticBezierTo(c.dx - w * 0.2, c.dy, c.dx, c.dy - w * 0.2)
          ..close();
        canvas.drawPath(leaf, Paint()..color = fg.o(0.75));
        break;

      case CoverStyle.bars:
        const heights = [0.35, 0.6, 0.85, 0.5, 0.7];
        final bw = w * 0.1;
        final gap = w * 0.06;
        final total = 5 * bw + 4 * gap;
        final start = (w - total) / 2;
        final base = h * 0.75;
        for (var i = 0; i < 5; i++) {
          final bh = heights[i] * h * 0.55;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(start + i * (bw + gap), base - bh, bw, bh),
              Radius.circular(bw / 2),
            ),
            Paint()..color = fg.o(0.5 + 0.1 * i),
          );
        }
        break;

      case CoverStyle.sun:
        canvas.drawCircle(Offset(w * 0.5, h * 0.42), w * 0.2, Paint()..color = fg);
        for (var i = 0; i < 3; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.22, h * (0.68 + 0.07 * i), w * 0.56, h * 0.035),
              Radius.circular(h * 0.02),
            ),
            Paint()..color = fg.o(0.7 - 0.2 * i),
          );
        }
        break;

      case CoverStyle.grid:
        for (var r = 0; r < 4; r++) {
          for (var col = 0; col < 4; col++) {
            canvas.drawCircle(
              Offset(w * (0.2 + 0.2 * col), h * (0.2 + 0.2 * r)),
              w * (0.03 + 0.012 * ((r + col) % 3)),
              Paint()..color = fg.o(0.35 + 0.2 * ((r * col) % 3)),
            );
          }
        }
        break;

      case CoverStyle.orbit:
        canvas.drawCircle(
          Offset(w * 0.5, h * 0.5),
          w * 0.3,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.025
            ..color = fg.o(0.6),
        );
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.1, Paint()..color = fg);
        canvas.drawCircle(Offset(w * 0.78, h * 0.3), w * 0.06, Paint()..color = fg.o(0.9));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CoverPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.pal != pal;
}
