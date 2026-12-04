import 'dart:async';
import 'package:flutter/material.dart';
import '../components/track_row.dart';
import '../models/mock_data.dart';
import '../models/player_state.dart';
import '../services/catalog.dart';
import '../theme/app_colors.dart';
import 'player_screen.dart';
import 'playlist_screen.dart';

enum _Deco { circleBottomRight, quarterRight, circleCenterRight, halfCircle, none }

class _Genre {
  final String label;
  final String tag;
  final Color color;
  final Color textColor;
  final _Deco deco;

  const _Genre(this.label, this.tag, this.color, this.textColor, this.deco);
}

const _genres = [
  _Genre('Pop', 'pop', AuralyxColors.genrePop, Colors.white, _Deco.circleBottomRight),
  _Genre('Hip Hop', 'hiphop', AuralyxColors.genreHipHop, Colors.white, _Deco.quarterRight),
  _Genre('Rock', 'rock', AuralyxColors.genreRock, Colors.white, _Deco.circleCenterRight),
  _Genre('Electronic', 'electronic', AuralyxColors.genreElectronic, AuralyxColors.voidBlack, _Deco.halfCircle),
  _Genre('Jazz', 'jazz', AuralyxColors.genreJazz, AuralyxColors.voidBlack, _Deco.none),
  _Genre('Chill', 'chillout', AuralyxColors.genreChill, AuralyxColors.voidBlack, _Deco.none),
];

class SearchScreen extends StatefulWidget {
  final PlayerState player;

  const SearchScreen({super.key, required this.player});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  Future<List<Track>>? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final q = value.trim();
    _debounce?.cancel();
    setState(() {
      _query = q;
      if (q.isEmpty) _results = null;
    });
    if (q.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() => _results = Catalog.instance.search(q));
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Search',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              onChanged: _onChanged,
              cursorColor: AuralyxColors.primary,
              style: const TextStyle(fontSize: 12.5),
              decoration: InputDecoration(
                hintText: 'Artists, songs, or podcasts',
                hintStyle: const TextStyle(color: AuralyxColors.textMuted, fontSize: 12.5),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: AuralyxColors.textSecondary,
                ),
                filled: true,
                fillColor: AuralyxColors.voidBlack,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AuralyxColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AuralyxColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_query.isEmpty) ...[
              const Text('Browse All', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.6,
                  padding: const EdgeInsets.only(bottom: 16),
                  children: _genres
                      .map(
                        (g) => _GenreCard(
                          genre: g,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PlaylistScreen(
                                playlist: Playlist(
                                  id: 'genre_${g.tag}',
                                  title: g.label,
                                  creator: 'Auralyx',
                                  info: g.label,
                                  tag: g.tag,
                                ),
                                player: widget.player,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ] else
              Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final future = _results;
    if (future == null) return const _Centered(child: _Spinner());

    return FutureBuilder<List<Track>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const _Centered(child: _Spinner());
        }
        if (snap.hasError) {
          return const _Centered(
            child: Text(
              'Could not search. Check your connection.',
              style: TextStyle(color: AuralyxColors.textSecondary, fontSize: 13),
            ),
          );
        }
        final tracks = snap.data ?? const <Track>[];
        if (tracks.isEmpty) {
          return _Centered(
            child: Text(
              'No results for "$_query"',
              style: const TextStyle(color: AuralyxColors.textSecondary, fontSize: 13),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: tracks
              .map(
                (t) => TrackRow(
                  track: t,
                  showThumb: true,
                  trailing: Text(
                    t.duration,
                    style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 10),
                  ),
                  onTap: () {
                    widget.player.play(t, queue: tracks);
                    openPlayer(context, widget.player);
                  },
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _Centered extends StatelessWidget {
  final Widget child;

  const _Centered({required this.child});

  @override
  Widget build(BuildContext context) => Center(child: child);
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(strokeWidth: 2, color: AuralyxColors.primary),
    );
  }
}

class _GenreCard extends StatelessWidget {
  final _Genre genre;
  final VoidCallback onTap;

  const _GenreCard({required this.genre, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          color: genre.color,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _DecoPainter(genre.deco))),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  genre.label,
                  style: TextStyle(
                    color: genre.textColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DecoPainter extends CustomPainter {
  final _Deco deco;

  _DecoPainter(this.deco);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final dark = Paint()..color = Colors.black.withAlpha(38);

    switch (deco) {
      case _Deco.circleBottomRight:
        canvas.drawCircle(Offset(w * 0.78, h * 0.95), h * 0.55, dark);
        break;
      case _Deco.quarterRight:
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.55, 0)
            ..lineTo(w, 0)
            ..lineTo(w, h)
            ..lineTo(w * 0.8, h)
            ..close(),
          dark,
        );
        break;
      case _Deco.circleCenterRight:
        canvas.drawCircle(
          Offset(w * 0.62, h * 0.62),
          h * 0.36,
          Paint()..color = const Color(0xFF2A2B2F),
        );
        break;
      case _Deco.halfCircle:
        canvas.drawCircle(Offset(w * 0.75, h * 1.05), h * 0.5, dark);
        break;
      case _Deco.none:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _DecoPainter oldDelegate) => oldDelegate.deco != deco;
}
