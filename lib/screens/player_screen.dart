import 'package:flutter/material.dart';
import '../components/cover_art.dart';
import '../components/play_circle.dart';
import '../models/mock_data.dart';
import '../models/player_state.dart';
import '../theme/app_colors.dart';
import 'artist_screen.dart';

void openPlayer(BuildContext context, PlayerState player) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => PlayerScreen(player: player)),
  );
}

/// Tela "Now Playing".
class PlayerScreen extends StatefulWidget {
  final PlayerState player;

  const PlayerScreen({super.key, required this.player});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  PlayerState get player => widget.player;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 8));
    player.addListener(_sync);
    _sync();
  }

  void _sync() {
    if (player.isPlaying && !player.isLoading) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    player.removeListener(_sync);
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: player,
          builder: (context, _) {
            final track = player.current;
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'NOW PLAYING',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            color: AuralyxColors.surface,
                            child: LayoutBuilder(
                              builder: (context, cons) {
                                final s = cons.maxWidth;
                                return RotationTransition(
                                  turns: _spin,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Positioned.fill(
                                        child: CustomPaint(painter: _DiscPainter()),
                                      ),
                                      // capa do álbum como rótulo central do disco
                                      if (track.imageUrl != null)
                                        CoverArt.track(track, size: s * 0.2, circle: true),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    track.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArtistScreen(player: player, name: track.artist),
                      ),
                    ),
                    child: Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AuralyxColors.accent, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const _Tag('SQ'),
                      const SizedBox(width: 6),
                      const _Tag('LYRICS'),
                      if (player.error != null) ...[
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            player.error!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AuralyxColors.error, fontSize: 10),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2,
                      activeTrackColor: AuralyxColors.primary,
                      inactiveTrackColor: AuralyxColors.border,
                      thumbColor: AuralyxColors.primary,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 4,
                        elevation: 0,
                        pressedElevation: 0,
                      ),
                      overlayShape: SliderComponentShape.noOverlay,
                    ),
                    child: Slider(
                      value: player.progress,
                      onChanged: player.seek,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatDuration(player.position),
                          style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 9),
                        ),
                        Text(
                          formatDuration(player.duration),
                          style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: player.toggleLike,
                        icon: Icon(
                          player.liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: player.liked ? AuralyxColors.primary : AuralyxColors.textPrimary,
                          size: 22,
                        ),
                      ),
                      IconButton(
                        onPressed: player.previous,
                        icon: const Icon(Icons.skip_previous_rounded, size: 28),
                      ),
                      PlayCircle(
                        size: 56,
                        playing: player.isPlaying,
                        loading: player.isLoading,
                        onTap: player.toggle,
                      ),
                      IconButton(
                        onPressed: player.next,
                        icon: const Icon(Icons.skip_next_rounded, size: 28),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AuralyxColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;

  const _Tag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AuralyxColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AuralyxColors.textMuted,
          fontSize: 7.5,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Disco de vinil do Figma (gira enquanto está tocando).
class _DiscPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(size.width / 2, size.height / 2);
    final ringRect = Rect.fromCircle(center: c, radius: s * 0.33);

    canvas.drawCircle(
      c,
      s * 0.33,
      Paint()
        ..color = const Color(0xFF2B2C31)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.07,
    );
    // reflexos, para a rotação ficar visível
    final shine = Paint()
      ..color = const Color(0xFF4A4C55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.07
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(ringRect, -0.9, 0.5, false, shine);
    canvas.drawArc(ringRect, 2.25, 0.5, false, shine);

    canvas.drawCircle(c, s * 0.09, Paint()..color = const Color(0xFF2B2C31));
    canvas.drawCircle(c, s * 0.035, Paint()..color = AuralyxColors.surface);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
