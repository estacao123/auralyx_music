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

class ArtistScreen extends StatefulWidget {
  final PlayerState player;
  final String name;

  const ArtistScreen({super.key, required this.player, required this.name});

  @override
  State<ArtistScreen> createState() => _ArtistScreenState();
}

class _ArtistScreenState extends State<ArtistScreen> {
  bool _following = false;
  late Future<List<Track>> _future;

  @override
  void initState() {
    super.initState();
    _future = Catalog.instance.tracksByArtist(widget.name);
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;

    return Scaffold(
      bottomNavigationBar: MiniPlayer(player: player, safeBottom: true),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 320,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1B1C20), AuralyxColors.voidBlack],
                ),
              ),
            ),
          ),
          Positioned(
            top: 30,
            right: -60,
            child: Opacity(
              opacity: 0.55,
              child: CoverArt(
                seed: CoverArt.seedOf(widget.name),
                size: 240,
                circle: true,
              ),
            ),
          ),
          SafeArea(
            child: FutureBuilder<List<Track>>(
              future: _future,
              builder: (context, snap) {
                final loading = snap.connectionState != ConnectionState.done;
                final tracks = snap.data ?? const <Track>[];
                final popular = tracks.take(5).toList();

                final albums = <String, Track>{};
                for (final t in tracks) {
                  if (t.album.isNotEmpty && !albums.containsKey(t.album)) {
                    albums[t.album] = t;
                  }
                }
                final releases = albums.values.take(2).toList();

                return AnimatedBuilder(
                  animation: player,
                  builder: (context, _) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      children: [
                        const Align(alignment: Alignment.centerLeft, child: BackArrow()),
                        const SizedBox(height: 90),
                        Text(
                          widget.name,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loading ? 'LOADING…' : 'ARTIST • ${tracks.length} TRACKS',
                          style: const TextStyle(
                            color: AuralyxColors.textMuted,
                            fontSize: 8.5,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => setState(() => _following = !_following),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                decoration: BoxDecoration(
                                  color: _following
                                      ? AuralyxColors.primary.o(0.15)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AuralyxColors.primary),
                                ),
                                child: Text(
                                  _following ? 'Following' : 'Follow',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                            const Spacer(),
                            PlayCircle(
                              size: 42,
                              playing: player.isPlaying && popular.any(player.isCurrent),
                              onTap: popular.isEmpty
                                  ? null
                                  : () {
                                      player.play(popular.first, queue: tracks);
                                      openPlayer(context, player);
                                    },
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        const Text(
                          'Popular',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        if (loading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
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
                        else if (popular.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              'No tracks found.',
                              style: TextStyle(color: AuralyxColors.textSecondary, fontSize: 12),
                            ),
                          )
                        else
                          ...List.generate(popular.length, (i) {
                            final t = popular[i];
                            return TrackRow(
                              track: t,
                              index: '${i + 1}',
                              active: player.isCurrent(t),
                              showThumb: true,
                              subtitle: t.plays.isNotEmpty ? t.plays : t.album,
                              trailing: Text(
                                t.duration,
                                style: const TextStyle(
                                  color: AuralyxColors.textMuted,
                                  fontSize: 9.5,
                                ),
                              ),
                              onTap: () {
                                player.play(t, queue: tracks);
                                openPlayer(context, player);
                              },
                            );
                          }),
                        if (releases.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          const Text(
                            'Releases',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _ReleaseCard(track: releases[0])),
                              const SizedBox(width: 12),
                              Expanded(
                                child: releases.length > 1
                                    ? _ReleaseCard(track: releases[1])
                                    : const SizedBox(),
                              ),
                            ],
                          ),
                        ],
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReleaseCard extends StatelessWidget {
  final Track track;

  const _ReleaseCard({required this.track});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Positioned.fill(child: CoverArt.track(track, radius: 0)),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withAlpha(170)],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.album,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Album',
                    style: TextStyle(color: AuralyxColors.textSecondary, fontSize: 9),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
