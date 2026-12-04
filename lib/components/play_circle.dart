import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Botão circular roxo de play/pause usado em todo o app.
class PlayCircle extends StatelessWidget {
  final double size;
  final bool playing;
  final bool loading;
  final VoidCallback? onTap;

  const PlayCircle({
    super.key,
    this.size = 40,
    this.playing = false,
    this.loading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AuralyxColors.primary,
        ),
        child: loading
            ? Padding(
                padding: EdgeInsets.all(size * 0.3),
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AuralyxColors.voidBlack,
                ),
              )
            : Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: AuralyxColors.voidBlack,
                size: size * 0.55,
              ),
      ),
    );
  }
}
