import 'package:flutter/material.dart';
import '../components/cover_art.dart';
import '../models/mock_data.dart';
import '../models/player_state.dart';
import '../services/catalog.dart';
import '../theme/app_colors.dart';
import 'artist_screen.dart';
import 'playlist_screen.dart';

/// Não existe no Figma: segue o mesmo estilo das demais telas.
class LibraryScreen extends StatefulWidget {
  final PlayerState player;

  const LibraryScreen({super.key, required this.player});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget cover;
  final VoidCallback onTap;

  _LibItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.cover,
    required this.onTap,
  });
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _filters = ['All', 'Playlists', 'Artists', 'Albums'];
  int _filter = 0;

  void _openPlaylist(Playlist p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlaylistScreen(playlist: p, player: widget.player)),
    );
  }

  void _openArtist(String name) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ArtistScreen(player: widget.player, name: name)),
    );
  }

  List<_LibItem> _items() {
    final items = <_LibItem>[];

    // Artistas e álbuns vêm das faixas em alta carregadas da API.
    final artists = <String, Track>{};
    final albums = <String, Track>{};
    for (final t in Catalog.instance.trending) {
      artists.putIfAbsent(t.artist, () => t);
      if (t.album.isNotEmpty) albums.putIfAbsent(t.album, () => t);
    }

    if (_filter == 0 || _filter == 1) {
      for (final p in AuralyxMockData.libraryPlaylists) {
        items.add(_LibItem(
          icon: Icons.queue_music_rounded,
          title: p.title,
          subtitle: 'Playlist • ${p.info}',
          cover: CoverArt.playlist(p, size: 56, radius: 10),
          onTap: () => _openPlaylist(p),
        ));
      }
    }
    if (_filter == 0 || _filter == 2) {
      for (final e in artists.entries.take(6)) {
        items.add(_LibItem(
          icon: Icons.person_rounded,
          title: e.key,
          subtitle: 'Artist',
          cover: CoverArt.track(e.value, size: 56, circle: true),
          onTap: () => _openArtist(e.key),
        ));
      }
    }
    if (_filter == 0 || _filter == 3) {
      for (final e in albums.entries.take(6)) {
        items.add(_LibItem(
          icon: Icons.album_rounded,
          title: e.key,
          subtitle: 'Album • ${e.value.artist}',
          cover: CoverArt.track(e.value, size: 56, radius: 10),
          onTap: () => _openArtist(e.value.artist),
        ));
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Catalog.instance,
      builder: (context, _) {
        final showQuick = _filter == 0 || _filter == 1;
        final items = _items();

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const Row(
                children: [
                  Text(
                    'Library',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5),
                  ),
                  Spacer(),
                  _CircleButton(Icons.search_rounded),
                  SizedBox(width: 8),
                  _CircleButton(Icons.add_rounded),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final selected = i == _filter;
                    return GestureDetector(
                      onTap: () => setState(() => _filter = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? AuralyxColors.primary : AuralyxColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? AuralyxColors.primary : AuralyxColors.border,
                          ),
                        ),
                        child: Text(
                          _filters[i],
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AuralyxColors.voidBlack
                                : AuralyxColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (showQuick) ...[
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _QuickTile(
                        icon: Icons.favorite_rounded,
                        label: 'Liked Songs',
                        colors: const [Color(0xFFB77AFF), Color(0xFFFF6B81)],
                        onTap: () => _openPlaylist(
                          Playlist(
                            id: 'liked',
                            title: 'Liked Songs',
                            creator: AuralyxMockData.userName,
                            info: 'Liked',
                            tracks: widget.player.likedTracks,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickTile(
                        icon: Icons.trending_up_rounded,
                        label: 'Trending',
                        colors: const [Color(0xFF20D6BC), Color(0xFF6FA8FF)],
                        onTap: () => _openPlaylist(
                          Playlist(
                            id: 'trending',
                            title: 'Trending Now',
                            creator: 'Auralyx',
                            info: 'Trending',
                            tracks: Catalog.instance.trending,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              ...items.map((it) => _LibraryRow(item: it)),
            ],
          ),
        );
      },
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;

  const _CircleButton(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(color: AuralyxColors.surface, shape: BoxShape.circle),
      child: Icon(icon, size: 18, color: AuralyxColors.textSecondary),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 56,
          color: AuralyxColors.surface,
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors,
                  ),
                ),
                child: Icon(icon, color: AuralyxColors.voidBlack, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryRow extends StatelessWidget {
  final _LibItem item;

  const _LibraryRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            item.cover,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(item.icon, size: 12, color: AuralyxColors.accent),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 10.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AuralyxColors.textMuted),
          ],
        ),
      ),
    );
  }
}
