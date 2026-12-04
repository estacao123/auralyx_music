import 'package:flutter/material.dart';
import '../components/back_arrow.dart';
import '../components/cover_art.dart';
import '../components/mini_player.dart';
import '../components/play_circle.dart';
import '../components/track_row.dart';
import '../models/mock_data.dart';
import '../models/player_state.dart';
import '../services/catalog.dart';
import '../theme/app_colors.dart';
import 'player_screen.dart';

class PlaylistScreen extends StatefulWidget {
  final Playlist playlist;
  final PlayerState player;

  const PlaylistScreen({super.key, required this.playlist, required this.player});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  Future<List<Track>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final tag = widget.playlist.tag;
    _future = tag == null ? null : Catalog.instance.tracksForTag(tag);
  }

  String _total(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) {
      return _scaffold(context, widget.playlist.tracks, loading: false, failed: false);
    }
    return FutureBuilder<List<Track>>(
      future: future,
      builder: (context, snap) => _scaffold(
        context,
        snap.data ?? const <Track>[],
        loading: snap.connectionState != ConnectionState.done,
        failed: snap.hasError,
      ),
    );
  }

  Widget _scaffold(
    BuildContext context,
    List<Track> tracks, {
    required bool loading,
    required bool failed,
  }) {
    final player = widget.player;
    final playlist = widget.playlist;
    final total = tracks.fold<int>(0, (a, t) => a + t.seconds);
    final info = loading ? 'Loading…' : '${tracks.length} Tracks, ${_total(total)}';

    return Scaffold(
      bottomNavigationBar: MiniPlayer(player: player, safeBottom: true),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: player,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Row(
                  children: [
                    const BackArrow(),
                    const Spacer(),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.more_vert_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Center(
                  child: SizedBox(
                    width: 172,
                    height: 172,
                    child: CoverArt.playlist(playlist, size: 172, radius: 10),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    playlist.title,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Created by ${playlist.creator} • $info',
                    style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 9.5),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const _RoundIcon(Icons.close_rounded),
                    const SizedBox(width: 8),
                    const _RoundIcon(Icons.arrow_downward_rounded),
                    const Spacer(),
                    PlayCircle(
                      size: 44,
                      playing: player.isPlaying && tracks.any(player.isCurrent),
                      onTap: tracks.isEmpty
                          ? null
                          : () {
                              player.play(tracks.first, queue: tracks);
                              openPlayer(context, player);
                            },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AuralyxColors.primary,
                        ),
                      ),
                    ),
                  )
                else if (tracks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Text(
                          failed ? 'Could not load tracks.' : 'No tracks found.',
                          style: const TextStyle(
                            color: AuralyxColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        if (failed) ...[
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () => setState(_load),
                            child: const Text(
                              'Try again',
                              style: TextStyle(
                                color: AuralyxColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  ...List.generate(tracks.length, (i) {
                    final t = tracks[i];
                    return TrackRow(
                      track: t,
                      index: (i + 1).toString().padLeft(2, '0'),
                      active: player.isCurrent(t),
                      trailing: const Icon(
                        Icons.more_vert_rounded,
                        size: 18,
                        color: AuralyxColors.textSecondary,
                      ),
                      onTap: () {
                        player.play(t, queue: tracks);
                        openPlayer(context, player);
                      },
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;

  const _RoundIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AuralyxColors.surface,
        border: Border.all(color: AuralyxColors.border),
      ),
      child: Icon(icon, size: 14, color: AuralyxColors.textSecondary),
    );
  }
}
