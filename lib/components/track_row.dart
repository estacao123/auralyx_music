import 'package:flutter/material.dart';
import '../models/mock_data.dart';
import 'cover_art.dart';
import '../theme/app_colors.dart';

/// Linha de faixa usada em Playlist ("01 Starlight Horizon"),
/// Artist > Popular ("1 [thumb] Neon Nocturne") e resultados de busca.
class TrackRow extends StatelessWidget {
  final Track track;
  final bool active;
  final VoidCallback onTap;
  final String? index;
  final bool showThumb;
  final String? subtitle;
  final Widget? trailing;

  const TrackRow({
    super.key,
    required this.track,
    required this.onTap,
    this.active = false,
    this.index,
    this.showThumb = false,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            if (index != null)
              SizedBox(
                width: 28,
                child: Text(
                  index!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: active ? AuralyxColors.primary : AuralyxColors.textMuted,
                  ),
                ),
              ),
            if (showThumb)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CoverArt.track(track, size: 40, radius: 8),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle ?? track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 10),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
