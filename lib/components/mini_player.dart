import 'package:flutter/material.dart';
import '../models/player_state.dart';
import '../screens/player_screen.dart';
import '../theme/app_colors.dart';
import 'cover_art.dart';
import 'play_circle.dart';

/// Mini player fixo: aparece assim que uma faixa começa a tocar e
/// permanece visível ao navegar entre as telas. Toque para abrir o player.
class MiniPlayer extends StatelessWidget {
  final PlayerState player;

  /// Use true quando o mini player fica rente à borda inferior da tela
  /// (sem a barra de navegação embaixo).
  final bool safeBottom;

  const MiniPlayer({super.key, required this.player, this.safeBottom = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: player,
      builder: (context, _) {
        if (!player.hasStarted) return const SizedBox.shrink();

        final t = player.current;
        final bottomInset = safeBottom ? MediaQuery.of(context).padding.bottom : 0.0;

        return Padding(
          padding: EdgeInsets.fromLTRB(12, 6, 12, 8 + bottomInset),
          child: GestureDetector(
            onTap: () => openPlayer(context, player),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AuralyxColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AuralyxColors.primary.o(0.35)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                    child: Row(
                      children: [
                        CoverArt.track(t, size: 40, radius: 8),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AuralyxColors.accent, fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        PlayCircle(
                          size: 34,
                          playing: player.isPlaying,
                          loading: player.isLoading,
                          onTap: player.toggle,
                        ),
                        IconButton(
                          onPressed: player.next,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                          icon: const Icon(Icons.skip_next_rounded, size: 24),
                        ),
                      ],
                    ),
                  ),
                  LinearProgressIndicator(
                    value: player.progress,
                    minHeight: 2,
                    backgroundColor: AuralyxColors.border,
                    valueColor: const AlwaysStoppedAnimation<Color>(AuralyxColors.primary),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
