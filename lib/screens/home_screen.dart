import 'package:flutter/material.dart';
import '../components/auralyx_avatar.dart';
import '../components/cover_art.dart';
import '../components/play_circle.dart';
import '../config.dart';
import '../models/mock_data.dart';
import '../models/player_state.dart';
import '../services/catalog.dart';
import '../theme/app_colors.dart';
import 'player_screen.dart';
import 'playlist_screen.dart';

class HomeScreen extends StatelessWidget {
  final PlayerState player;

  const HomeScreen({super.key, required this.player});

  void _playQueue(BuildContext context, List<Track> queue, int index) {
    if (queue.isEmpty) return;
    player.play(queue[index], queue: queue);
    openPlayer(context, player);
  }

  Future<void> _playTag(BuildContext context, String tag) async {
    try {
      final tracks = await Catalog.instance.tracksForTag(tag);
      if (!context.mounted) return;
      _playQueue(context, tracks, 0);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load this playlist.')),
      );
    }
  }

  void _openPlaylist(BuildContext context, Playlist p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlaylistScreen(playlist: p, player: player)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([player, Catalog.instance]),
      builder: (context, _) {
        final catalog = Catalog.instance;

        // Recently Played: o que o usuário tocou; completa com as tendências.
        final recent = <Track>[...player.recent];
        for (final t in catalog.trending) {
          if (recent.length >= 2) break;
          if (!recent.any((r) => r.id == t.id)) recent.add(t);
        }

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            children: [
              _Header(),
              if (!hasJamendoKey) ...[
                const SizedBox(height: 16),
                const _DemoBanner(),
              ],
              const SizedBox(height: 22),
              const Text(
                'CURATED FOR YOU',
                style: TextStyle(
                  color: AuralyxColors.accent,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Daily Resonance',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4),
              ),
              const SizedBox(height: 14),
              _HeroCard(
                onTap: () => _openPlaylist(context, AuralyxMockData.libraryPlaylists[1]),
                onPlay: () => _playTag(context, 'electronic'),
              ),
              const SizedBox(height: 26),
              const _SectionTitle('Recently Played'),
              const SizedBox(height: 12),
              if (recent.length >= 2)
                Row(
                  children: [
                    Expanded(
                      child: _RecentCard(
                        title: recent[0].title,
                        subtitle: recent[0].artist,
                        art: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AuralyxColors.accent, width: 2.5),
                          ),
                        ),
                        onTap: () => _playQueue(context, recent, 0),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RecentCard(
                        title: recent[1].title,
                        subtitle: recent[1].artist,
                        art: SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: CustomPaint(painter: _ArcPainter()),
                        ),
                        onTap: () => _playQueue(context, recent, 1),
                      ),
                    ),
                  ],
                )
              else
                _StatusBox(
                  height: 134,
                  loading: catalog.loadingTrending,
                  error: catalog.trendingError,
                  onRetry: () => catalog.loadTrending(force: true),
                ),
              const SizedBox(height: 26),
              const _SectionTitle('Trending Now'),
              const SizedBox(height: 12),
              if (catalog.trending.isEmpty)
                _StatusBox(
                  height: 172,
                  loading: catalog.loadingTrending,
                  error: catalog.trendingError,
                  onRetry: () => catalog.loadTrending(force: true),
                )
              else
                SizedBox(
                  height: 172,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: catalog.trending.length > 12 ? 12 : catalog.trending.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final t = catalog.trending[i];
                      return GestureDetector(
                        onTap: () => _playQueue(context, catalog.trending, i),
                        child: SizedBox(
                          width: 120,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CoverArt.track(t, size: 120, radius: 14),
                              const SizedBox(height: 8),
                              Text(
                                t.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 9.5),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 26),
              const _SectionTitle('Made for You'),
              const SizedBox(height: 12),
              SizedBox(
                height: 172,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: AuralyxMockData.libraryPlaylists.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final p = AuralyxMockData.libraryPlaylists[i];
                    return GestureDetector(
                      onTap: () => _openPlaylist(context, p),
                      child: SizedBox(
                        width: 120,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CoverArt.playlist(p, size: 120, radius: 14),
                            const SizedBox(height: 8),
                            Text(
                              p.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              p.info,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 9.5),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AuralyxAvatar(size: 34),
        const SizedBox(width: 10),
        const Text(
          AuralyxMockData.userName,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AuralyxColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 18,
                color: AuralyxColors.textSecondary,
              ),
            ),
            Positioned(
              top: 7,
              right: 8,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: AuralyxColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AuralyxColors.surface, width: 1.2),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AuralyxColors.accent.o(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuralyxColors.accent.o(0.35)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: AuralyxColors.accent),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Demo mode: add your Jamendo client_id in lib/config.dart to play real music.',
              style: TextStyle(color: AuralyxColors.textSecondary, fontSize: 10.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));
  }
}

class _StatusBox extends StatelessWidget {
  final double height;
  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  const _StatusBox({
    required this.height,
    required this.loading,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AuralyxColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: AuralyxColors.primary),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error ?? 'Nothing here yet.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AuralyxColors.textSecondary, fontSize: 11),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: onRetry,
                  child: const Text(
                    'Try again',
                    style: TextStyle(
                      color: AuralyxColors.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback onPlay;

  const _HeroCard({required this.onTap, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 150,
          color: AuralyxColors.surface,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _WavePainter())),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Midnight\nTheory',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.1),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Electronic • Curated mix',
                      style: TextStyle(color: AuralyxColors.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: PlayCircle(size: 32, onTap: onPlay),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget art;
  final VoidCallback onTap;

  const _RecentCard({
    required this.title,
    required this.subtitle,
    required this.art,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 134,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AuralyxColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Center(child: art)),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.42)
      ..cubicTo(w * 0.25, h * 0.28, w * 0.45, h * 0.52, w * 0.66, h * 0.64)
      ..cubicTo(w * 0.80, h * 0.72, w * 0.92, h * 0.70, w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = AuralyxColors.primary.o(0.30));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.62)
      ..quadraticBezierTo(w * 0.5, h * 0.05, w, h * 0.55);
    canvas.drawPath(
      path,
      Paint()
        ..color = AuralyxColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
